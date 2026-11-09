SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[DbSchemaLog_GenerateDeployScript]
(
    @SessionId int
)
as
begin
    set nocount on;

    -- =========================================================================
    -- Separators
    -- =========================================================================
    declare @Sep1 nvarchar(130) = N'-- ' + replicate(N'=', 117);
	declare @Sep2 nvarchar(130) = N'---' + replicate(N'-', 117);

    -- Working variables
    declare @Msg                    nvarchar(max);
    declare @FQN                    nvarchar(260);
    declare @DropStatement          nvarchar(500);
    declare @Id                     int;
    declare @EventType              nvarchar(128);
    declare @SchemaName             nvarchar(128);
    declare @TargetObjectType       nvarchar(128);
    declare @TargetObjectName       nvarchar(128);
    declare @ChangeScript           nvarchar(max);
    declare @TargetObjectDefinition nvarchar(max);

    -- =========================================================================
    -- Validate session
    -- =========================================================================
    declare
        @SessionTicket       nvarchar(64)
        ,@SessionDescription nvarchar(max)
        ,@SessionLoginName   nvarchar(128)
        ,@SessionStartedAt   datetime2(7)
        ,@SessionCompletedAt datetime2(7);

    select
        @SessionTicket       = Ticket
        ,@SessionDescription = Description
        ,@SessionLoginName   = LoginName
        ,@SessionStartedAt   = StartedAt
        ,@SessionCompletedAt = CompletedAt
    from app.DbSchemaLog_Sessions
    where ID = @SessionId;

    if @SessionLoginName is null
    begin
        raiserror(N'Session %d was not found in app.DbSchemaLog_Sessions.', 16, 1, @SessionId);
        return;
    end

    -- =========================================================================
    -- Header
    -- =========================================================================
    exec app.PrintMax @str = @Sep1;
    exec app.PrintMax @str = N'-- app.DbSchemaLog_GenerateDeployScript';

    set @Msg = N'-- Generated (UTC) : ' + convert(nvarchar(30), getutcdate(), 120);
    exec app.PrintMax @str = @Msg;

    set @Msg = N'-- Session         : ' + cast(@SessionId as nvarchar(20))
        + isnull(N'  |  Ticket: '      + @SessionTicket,      N'')
        + isnull(N'  |  '              + @SessionDescription,  N'');
    exec app.PrintMax @str = @Msg;

    set @Msg = N'-- Login           : ' + @SessionLoginName
        + N'  |  Started: ' + convert(nvarchar(30), @SessionStartedAt, 120)
        + isnull(
            N'  |  Completed: ' + convert(nvarchar(30), @SessionCompletedAt, 120),
            N'  |  [ACTIVE - not yet completed]'
          );
    exec app.PrintMax @str = @Msg;
    exec app.PrintMax @str = @Sep1;
    exec app.PrintMax @str = N'';

	print '--';
	print '-- Start deploy session';
	print '--';
	print 'if exists(select * from app.DbSchemaLog_Sessions where LoginName = suser_name() and IsActive = 1) exec app.DbSchemaLog_EndSession';
    -- Start a deploy session carrying the original ticket and description
    set @Msg = N'exec app.DbSchemaLog_StartSession'
        + N' @Ticket = ' + isnull(N'''' + replace(@SessionTicket, N'''', N'''''') + N'''', N'NULL')
        + N', @Description = ''' + N'Deploy'
            + isnull(N': ' + replace(@SessionDescription, N'''', N''''''), N'')
        + N''';';
    exec app.PrintMax @str = @Msg;
    exec app.PrintMax @str = N'GO';    
	print '';
	print '';

    -- =========================================================================
    -- Materialize session log
    -- =========================================================================
    select
        l.Id
        ,l.EventType
        ,l.SchemaName
        ,l.ObjectType
        ,l.ObjectName
        ,l.TargetObjectType
        ,l.TargetObjectName
        ,l.TargetObjectDefinition
        ,ChangeScript = l.[EventData].value('(/EVENT_INSTANCE/TSQLCommand/CommandText)[1]', 'nvarchar(max)')
        ,IsModule = case
            when l.TargetObjectType in (N'PROCEDURE', N'VIEW', N'FUNCTION', N'TRIGGER', N'SYNONYM')
            then 1 else 0 end
        ,IsTableRelated = case
            when l.TargetObjectType = N'TABLE'
            then 1 else 0 end
    into #SessionLog
    from app.DbSchemaLog l
    where l.SessionId = @SessionId;

    -- Objects whose net effect in the session is nothing:
    -- the last event recorded is a DROP and the object was also created within the same session.
    -- These are excluded from the deploy script entirely.
    select isnull(SchemaName, N'') as SchemaName, TargetObjectName, TargetObjectType
    into #SkipObjects
    from #SessionLog
    group by isnull(SchemaName, N''), TargetObjectName, TargetObjectType
    having
        -- last event (highest Id) is a DROP
        max(case when EventType like N'DROP%' then Id else 0 end) = max(Id)
        -- AND the object was also created within the session
        and max(case when EventType like N'CREATE%' then 1 else 0 end) = 1;

    -- =========================================================================
    -- PHASE 1 OF 2 : TABLE CHANGES
    --
    -- All DDL operations on tables are replayed in full chronological order.
    -- This covers CREATE TABLE, ALTER TABLE (add/drop column, add/drop index,
    -- constraints, etc.) as well as DROP TABLE.
    -- =========================================================================
    if exists (
        select 1 from #SessionLog sl
        where sl.IsTableRelated = 1
          and not exists (
              select 1 from #SkipObjects sk
              where sk.SchemaName      = isnull(sl.SchemaName, N'')
                and sk.TargetObjectName = sl.TargetObjectName
                and sk.TargetObjectType = sl.TargetObjectType
          )
    )
    begin
        declare table_cursor cursor local fast_forward for
            select sl.Id, sl.EventType, sl.SchemaName, sl.TargetObjectType, sl.TargetObjectName, sl.ChangeScript
            from #SessionLog sl
            where sl.IsTableRelated = 1
              and not exists (
                  select 1 from #SkipObjects sk
                  where sk.SchemaName      = isnull(sl.SchemaName, N'')
                    and sk.TargetObjectName = sl.TargetObjectName
                    and sk.TargetObjectType = sl.TargetObjectType
              )
            order by sl.Id;

        open table_cursor;
        fetch next from table_cursor into @Id, @EventType, @SchemaName, @TargetObjectType, @TargetObjectName, @ChangeScript;

        while @@fetch_status = 0
        begin
            set @FQN =
                case
                    when @SchemaName is not null
                        then quotename(@SchemaName) + N'.' + quotename(@TargetObjectName)
                    else
                        quotename(@TargetObjectName)
                end;

			exec app.PrintMax @str = @Sep2;
            set @Msg = N'-- ' + isnull(@FQN, N'?') + N'  (' + cast(@Id as nvarchar(20)) + N')';
            exec app.PrintMax @str = @Msg;
            exec app.PrintMax @str = @Sep2;

            if nullif(ltrim(rtrim(@ChangeScript)), N'') is not null
            begin
                exec app.PrintMax @str = @ChangeScript;
                exec app.PrintMax @str = N'GO';
            end
            else
            begin
                set @Msg = N'-- WARNING: ChangeScript is empty for ' + isnull(@FQN, N'?') + N' (' + cast(@Id as nvarchar(20)) + N').';
                exec app.PrintMax @str = @Msg;
            end

            print N'';
			print N'';

            fetch next from table_cursor into @Id, @EventType, @SchemaName, @TargetObjectType, @TargetObjectName, @ChangeScript;
        end

        close table_cursor;
        deallocate table_cursor;
    end

    -- =========================================================================
    -- PHASE 2 OF 2 : MODULE CHANGES
    --
    -- Modules: PROCEDURE, VIEW, FUNCTION, TRIGGER, SYNONYM.
    -- Only the final logged state of each module in the session is used.
    -- If the last event is a DROP (EventType LIKE 'DROP%'), only a
    -- DROP IF EXISTS is emitted. Otherwise: DROP IF EXISTS + GO + CREATE + GO.
    --
    -- TargetObjectDefinition always holds the full CREATE script (never ALTER).
    -- Deploy order: FUNCTION -> VIEW -> PROCEDURE -> TRIGGER -> SYNONYM
    -- =========================================================================

    -- Latest log entry per module (SchemaName / TargetObjectName / TargetObjectType)
    -- Excludes modules that were created and net-dropped within the session.
    select s.Id, s.EventType, s.SchemaName, s.TargetObjectType, s.TargetObjectName, s.TargetObjectDefinition, m.FirstId
    into #ModuleLatest
    from #SessionLog s
    inner join
    (
        select
            isnull(SchemaName, N'') as SchemaName
            ,TargetObjectName
            ,TargetObjectType
            ,max(Id) as MaxId
            ,min(Id) as FirstId
        from #SessionLog
        where IsModule = 1
        group by isnull(SchemaName, N''), TargetObjectName, TargetObjectType
    ) m on
        isnull(s.SchemaName, N'') = m.SchemaName
        and s.TargetObjectName    = m.TargetObjectName
        and s.TargetObjectType    = m.TargetObjectType
        and s.Id                  = m.MaxId
    where not exists (
        select 1 from #SkipObjects sk
        where sk.SchemaName      = isnull(s.SchemaName, N'')
          and sk.TargetObjectName = s.TargetObjectName
          and sk.TargetObjectType = s.TargetObjectType
    );

    if exists (select 1 from #ModuleLatest)
    begin
        declare module_cursor cursor local fast_forward for
            select Id, EventType, SchemaName, TargetObjectType, TargetObjectName, TargetObjectDefinition
            from #ModuleLatest
            order by FirstId;

        open module_cursor;
        fetch next from module_cursor into @Id, @EventType, @SchemaName, @TargetObjectType, @TargetObjectName, @TargetObjectDefinition;

        while @@fetch_status = 0
        begin
            set @FQN =
                case
                    when @SchemaName is not null
                        then quotename(@SchemaName) + N'.' + quotename(@TargetObjectName)
                    else
                        quotename(@TargetObjectName)
                end;

            exec app.PrintMax @str = @Sep2;
            set @Msg = N'-- ' + isnull(@FQN, N'?') + N'  (' + cast(@Id as nvarchar(20)) + N')';
            exec app.PrintMax @str = @Msg;
            exec app.PrintMax @str = @Sep2;

            -- Build DROP IF EXISTS statement
            set @DropStatement = case @TargetObjectType
                when N'PROCEDURE' then N'DROP PROCEDURE IF EXISTS ' + @FQN + N';'
                when N'VIEW'      then N'DROP VIEW IF EXISTS '      + @FQN + N';'
                when N'FUNCTION'  then N'DROP FUNCTION IF EXISTS '  + @FQN + N';'
                when N'SYNONYM'   then N'DROP SYNONYM IF EXISTS '   + @FQN + N';'
                when N'TRIGGER'   then
                    case
                        when @SchemaName is not null
                            then N'DROP TRIGGER IF EXISTS ' + @FQN + N';'
                        else
                            N'DROP TRIGGER IF EXISTS ' + quotename(@TargetObjectName) + N' ON DATABASE;'
                    end
                else N'-- WARNING: Cannot generate DROP for type: ' + isnull(@TargetObjectType, N'?')
            end;

            exec app.PrintMax @str = @DropStatement;
            exec app.PrintMax @str = N'GO';

            -- Emit CREATE only when the object was not dropped
            if @EventType not like N'DROP%'
            begin
                if nullif(ltrim(rtrim(@TargetObjectDefinition)), N'') is not null
                begin
                    exec app.PrintMax @str = @TargetObjectDefinition;
                    exec app.PrintMax @str = N'GO';
                end
                else
                begin
                    set @Msg = N'-- WARNING: TargetObjectDefinition is empty for '
                        + isnull(@FQN, N'?') + N' (' + cast(@Id as nvarchar(20)) + N'). Manual intervention required.';
                    exec app.PrintMax @str = @Msg;
                end
            end

			print N'';
			print N'';

            fetch next from module_cursor into @Id, @EventType, @SchemaName, @TargetObjectType, @TargetObjectName, @TargetObjectDefinition;
        end

        close module_cursor;
        deallocate module_cursor;
    end

    -- =========================================================================
    -- Footer
    -- =========================================================================
    exec app.PrintMax @str = N'exec app.DbSchemaLog_EndSession;';
    exec app.PrintMax @str = N'GO';
    exec app.PrintMax @str = N'';
    exec app.PrintMax @str = @Sep1;
    set @Msg = N'-- End of deploy script | Session: ' + cast(@SessionId as nvarchar(20));
    exec app.PrintMax @str = @Msg;
    exec app.PrintMax @str = @Sep1;

    drop table #SessionLog;
    drop table #ModuleLatest;
    drop table #SkipObjects;
end

GO
