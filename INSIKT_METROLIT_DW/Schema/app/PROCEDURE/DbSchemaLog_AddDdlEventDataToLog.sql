SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[DbSchemaLog_AddDdlEventDataToLog]
(
	@EventData xml
)
as
begin
    set nocount on;
	/*
	-- Disable DbSchemaLog in current session
	EXEC sys.sp_set_session_context 
		@key = N'DbSchemaLog', 
		@value = 'Disable'

	-- Do not print DbSchemaLog messages to output
	EXEC sys.sp_set_session_context 
		@key = N'DbSchemaLog', 
		@value = 'Silent'
	*/
    declare @DbSchemaLogSession varchar(32) = isnull(cast(SESSION_CONTEXT(N'DbSchemaLog') as varchar(32)), '');
	if @DbSchemaLogSession = 'Disable' return;

	declare 
		@SessionEnforcementMode int = 0
		,@Verbosity int = 2

    begin try
		select @SessionEnforcementMode = cast(value as int) from sys.extended_properties where name = 'DbSchemaLog_SessionEnforcementMode'
		select @Verbosity = cast(value as int) from sys.extended_properties where name = 'DbSchemaLog_Verbosity'
		if @DbSchemaLogSession = 'Silent' set @Verbosity = 0;

		declare @LogToThisConnection bit = 1;
		if @Verbosity < 0
			begin
				set @Verbosity = ABS(@Verbosity);
				set @LogToThisConnection = isnull(cast(session_context(N'DbSchemaLog_LogToThisConnection') as bit), 1)

				if @LogToThisConnection = 1
					exec sys.sp_set_session_context 
						@key = N'DbSchemaLog_LogToThisConnection', 
						@value = 0;				
			end;
		

		declare
			@LoginName nvarchar(128)
			,@UserName nvarchar(128)
			,@SchemaName nvarchar(128)
			,@ObjectName nvarchar(128)
			,@TargetObjectName nvarchar(128)
			,@EventType nvarchar(128)
			,@ObjectType nvarchar(128)
			,@TargetObjectType nvarchar(128)

			,@TableFQN nvarchar(256)
			,@ObjectCreateScript nvarchar(max)

		
			

		select
			@LoginName = @Eventdata.value('(/EVENT_INSTANCE/LoginName)[1]', 'nvarchar(128)')
			,@UserName = @Eventdata.value('(/EVENT_INSTANCE/UserName)[1]', 'nvarchar(128)')
			,@SchemaName = @Eventdata.value('(/EVENT_INSTANCE/SchemaName)[1]', 'nvarchar(128)')
			,@ObjectName = @Eventdata.value('(/EVENT_INSTANCE/ObjectName)[1]', 'nvarchar(128)')
			,@TargetObjectName = @Eventdata.value('(/EVENT_INSTANCE/TargetObjectName)[1]', 'nvarchar(128)')
			,@EventType = @Eventdata.value('(/EVENT_INSTANCE/EventType)[1]', 'nvarchar(128)')
			,@ObjectType = @Eventdata.value('(/EVENT_INSTANCE/ObjectType)[1]', 'nvarchar(128)')
			,@TargetObjectType = @Eventdata.value('(/EVENT_INSTANCE/TargetObjectType)[1]', 'nvarchar(128)')

		if @LoginName is null set @LoginName = suser_name()
		--
		-- Alla event är inte nödvändiga att logga
		--
		if @EventType in
			(
				'UPDATE_STATISTICS'
			)
				return;
		--
		-- För Rename-event vill vi ha nya namnet som TargetObject
		-- 
		if @EventType = 'RENAME'
			select 
				@TargetObjectName = @Eventdata.value('(/EVENT_INSTANCE/NewObjectName)[1]', 'nvarchar(128)')
				,@TargetObjectType = @ObjectType
			
		--
		-- Sätt inte TargetObjectName till det som synonymen pekar på.
		--
		if @ObjectType = 'SYNONYM'
			select 
				@TargetObjectName = @ObjectName
				,@TargetObjectType = @ObjectType

		--
		-- I de fall TargetObject saknas sätter vi target object till Event-object.
		-- Det för att underlätta utsökning av ett specifikt objekt.
		--
		if @TargetObjectName is null
			select
				@TargetObjectName = @ObjectName
				,@TargetObjectType = @ObjectType
					

		if @TargetObjectType = N'TABLE'
			set @TableFQN = isnull(quotename(@SchemaName) + N'.', N'') + quotename(@TargetObjectName)
		if @TableFQN is null and @ObjectType = N'TABLE'
			set @TableFQN = isnull(quotename(@SchemaName) + N'.',N'') + quotename(@ObjectName)

		declare @ObjectFQN nvarchar(max) = isnull(quotename(@SchemaName) + '.',N'') + quotename(@TargetObjectName)

		--
		-- Exkludera objekt vi inte vill ska hamna i DbSchemaLoggen.
		--
		declare @ExcludeTypeID int
		
		select
			@ExcludeTypeID = isnull(MIN(ExcludeTypeID), 0)
		from
			app.DbSchemaLog_ExcludeRules
		where
			@TargetObjectName like [TargetObjectName]
			and isnull(@SchemaName, N'') like [SchemaName]
			and @TargetObjectType like [TargetObjectType]
				
		if @ExcludeTypeID = 1
			return;


		if @TableFQN is not null
			begin
				exec 
					app.GetCreateTableScript
						@SQL = @ObjectCreateScript output
						,@object_name = @TableFQN
			end
		else
			begin
				select 
					@ObjectCreateScript = OBJECT_DEFINITION(object_id(isnull(quotename(@SchemaName) + N'.', N'') + quotename(@ObjectName)))
					
			end

		if @ObjectCreateScript is null
			set @ObjectCreateScript = @Eventdata.value('(/EVENT_INSTANCE/TSQLCommand/CommandText)[1]', 'nvarchar(max)')


			

		declare 
			@ActiveSessionId int
			,@ActiveSessionDescription nvarchar(max)
		select
			@ActiveSessionId = ID
			,@ActiveSessionDescription = 
				coalesce
				(
					Ticket + ' - ' + Description,
					Ticket,
					Description
				)

		from
			app.DbSchemaLog_Sessions
		where
			LoginName = @LoginName
			and IsActive = 1

		if @SessionEnforcementMode >= 2 and @ActiveSessionId is null and @ExcludeTypeID = 0
			begin
				if @@trancount > 0 rollback tran
				raiserror(N'Schema changes are not permitted because you do not have an active DbSchemaLog session.
Start one by executing:
exec app.DbSchemaLog_StartSession 
	@Ticket = ''''
	,@Description = ''''', 16, 1);
			end
		
		
		declare @ConflictingSessions nvarchar(max) = null

		select
			@ConflictingSessions = isnull(@ConflictingSessions, 'CONFLICT - The following sessions is changeing the same object:' + nchar(13) + nchar(10)) +
					N'--   * Session: ' + cast(s.ID as nvarchar(max))
					+ isnull(N', Login:' + s.LoginName, N'')
					+ isnull(N', Ticket:' + s.Ticket, N'')
					+ isnull(N', Description:' + s.Description, N'')
					+ nchar(13) + nchar(10)
		from
			app.DbSchemaLog_Sessions s
		where
			s.IsActive = 1
			and s.ID <> isnull(@ActiveSessionId, 0)
			and exists (
				select 1
				from app.DbSchemaLog l
				where
					l.SessionId = s.ID
					and l.[TargetObjectName] = @TargetObjectName
					and l.[SchemaName] = @SchemaName
					and l.[TargetObjectType] = @TargetObjectType
			)
		
		if @ConflictingSessions is not null and @SessionEnforcementMode >= 1
			begin
				if @@trancount > 0 rollback tran;				
				set @ConflictingSessions = @ConflictingSessions + nchar(13) + nchar(10)
					+ N'Contact user/users in above to resolve possible conflicts.' + nchar(13) + nchar(10)					

				raiserror('ERROR - %s', 16, 10, @ConflictingSessions);
			end


		declare @NewLogPosts table(ID int not null)
		insert into [app].[DbSchemaLog]
		(    
			[EventType]
			,[SchemaName]
			,[ObjectName]
			,[ObjectType]
			,[TargetObjectName]				
			,[TargetObjectType]
			,[TargetObjectDefinition]

			,[EventData]
			,[SessionId]
			,[LoginName]
		)
		output inserted.ID into @NewLogPosts(ID)
		select
			[EventType] = @EventType
			,[SchemaName] = @SchemaName
			,[ObjectName] = @ObjectName
			,[ObjectType] = @ObjectType
			,[TargetObjectName] = @TargetObjectName
			,[TargetObjectType] = @TargetObjectType
			,[TargetObjectDefinition] = @ObjectCreateScript

			,[EventData] = @Eventdata
			,[SessionId] = @ActiveSessionId
			,[LoginName] = @LoginName
		where
			@TargetObjectType in 
			(
				'PROCEDURE'
				,'VIEW'
				,'FUNCTION'
				,'SYNONYM'
				,'TABLE'
				,'TRIGGER'
			)
		union all
		select
			[EventType] = 'DROP_RENAME_OLD'
			,[SchemaName] = @SchemaName
			,[ObjectName] = @ObjectName
			,[ObjectType] = @ObjectType
			,[TargetObjectName] = @ObjectName
			,[TargetObjectType] = @TargetObjectType
			,[TargetObjectDefinition] = N'DROP  ' +  @TargetObjectType + ' ' + isnull(quotename(@SchemaName) + N'.', N'') + quotename(@ObjectName)

			,[EventData] = @Eventdata
			,[SessionId] = @ActiveSessionId
			,[LoginName] = @LoginName
		where
			@EventType = 'RENAME'

		declare @MinLogId int = (select min(ID) from @NewLogPosts);
		

		
		if @MinLogId is not null and @Verbosity > 0 and (@LogToThisConnection = 1 or @ConflictingSessions is not null)
			begin			
				declare @LogIds nvarchar(max) = null
				select @LogIds = isnull(@LogIds + N', ', N'') + cast(ID as nvarchar(max)) from @NewLogPosts
				print '--------------------------------------------------------------------------------------------------------------------------------------------------------';
				print '-- DbSchemaLog: ' + + @ObjectFQN + ' -> Session: ' + isnull(cast(@ActiveSessionID as nvarchar(max)) + isnull(N' ' + @ActiveSessionDescription, N''), N'<MISSING>');		
				if @ActiveSessionId is null and @Verbosity >= 2
					begin				
						print '--   The change has been logged, but is not associated with any session.';
						print '--   For better traceability, all changes should be performed within a session.';
						print '-- ';
						print '--   To create a session and include these changes, run:';
						print '--       exec app.DbSchemaLog_StartSession @Ticket = ''<JiraTicket>'', @Description = ''<description>'', @IncludeChangesSinceLogId = ' + cast(@MinLogId as varchar(20));
					end

				
				if @ConflictingSessions is not null
					begin
						print '-- '
				
						print '-- WARNING - CONFLICT - The following sessions is changeing the same object:'
						print @ConflictingSessions;
						print '--   Contact user/users in above to resolve possible conflicts.';				
					end
				if (@ActiveSessionId is null or @ConflictingSessions is not null) and @Verbosity >= 2
					begin
						print '-- '				
						print '-- TIP: It is possible to move this change to another session using the following update query:';
						print '--    update app.DbSchemaLog set SessionId = XXX where ID in (' + @LogIds + ')';
					end
				print '--------------------------------------------------------------------------------------------------------------------------------------------------------';
				print '';
			end
    end try
    begin catch
		if @@TRANCOUNT = 0 throw;
		if @Verbosity > 0
			begin
				declare @err nvarchar(max) = error_message();
				raiserror('-- DbSchemaLog failed: %s', 10, 1, @err) with nowait;
			end;
		return;
    end catch    
end

GO
