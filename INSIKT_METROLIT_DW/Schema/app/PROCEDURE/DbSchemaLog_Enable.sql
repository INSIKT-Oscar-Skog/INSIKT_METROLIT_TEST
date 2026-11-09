SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[DbSchemaLog_Enable]
(
    @Enable bit = 1

    ,@TriggerType varchar(32) = NULL
        -- NULL = Auto-detect (use server-level DDL trigger if enabled; otherwise database-level DDL trigger).
        -- ServerDdlTrigger = Use a server-scoped DDL trigger for DbSchemaLog.
        -- DatabaseDdlTrigger = Use a database-scoped DDL trigger for DbSchemaLog.

    ,@Verbosity int = -2
        -- 0 = Silent (only lock warnings and errors are shown).
        -- 1 = Show session information on schema changes.
        -- 2 = Show usage tips for DbSchemaLog.
		-- * Negative @Verbosity value only outputs session information one time per database connection.

    ,@SessionEnforcementMode int = 0 
        -- 0 = Optional with warning.
        -- 1 = Optional with lock.
        -- 2 = Required with lock.
)
as
set nocount on;
begin try
	declare 
		@DatabaseTriggerExists bit = 0
		,@DatabaseTriggerEnabled bit = 0
		,@ServerTriggerExists bit = 0
		,@ServerTriggerEnabled bit = 0
		,@DynSQL varchar(max)

	
	if @Verbosity is null or @Verbosity not in (0,1,2,-1,-2)
		raiserror('@Verbosity = %i is not valid.', 16, 10, @Verbosity);
	
	if @SessionEnforcementMode is null or @SessionEnforcementMode not in (0,1,2)
		raiserror('@SessionEnforcementMode = %i is not valid.', 16, 10, @SessionEnforcementMode);
	
	

	select 
		@DatabaseTriggerExists = iif(object_id <> 0, 1, 0)
		,@DatabaseTriggerEnabled = iif(is_disabled = 0, 1, 0)
	From 
		sys.triggers where name = 'Trigger_Add_DbSchemaLog'

	if has_perms_by_name(null, null, 'VIEW ANY DEFINITION') = 1
		begin
			select
				@ServerTriggerExists = iif(object_id <> 0, 1, 0)
				,@ServerTriggerEnabled = iif(is_disabled = 0, 1, 0)
			from
				sys.server_triggers
			where
				name = 'ServerTrigger_Add_DbSchemaLog'
				and parent_class = 100 -- SERVER
		end
	else
		begin
			--
			-- Eftersom rättigheter saknas att läsa från sys.server_triggers gör vi ett faktiskt test om en global trigger finns och är enablad.		
			--
			declare 
				@TempTriggerType varchar(32) = isnull((select cast(value as varchar(max)) from sys.extended_properties where class = 0 and name = 'DbSchemaLog'), 'Disabled')
				,@TempDbSchemaLogSession sql_variant = SESSION_CONTEXT(N'DbSchemaLog');

			-- Do not print DbSchemaLog messages to output
			EXEC sys.sp_set_session_context 
				@key = N'DbSchemaLog', 
				@value = 'Silent'

			if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog')
				exec sp_updateextendedproperty 'DbSchemaLog', 'ServerDdlTrigger';
			else
				exec sp_addextendedproperty 'DbSchemaLog', 'ServerDdlTrigger';
			begin try
				declare 
					@MaxLogID int = (select isnull(max(id), 0) from app.DbSchemaLog)		
					,@TestProcName sysname = 'Tmp_DbSchemaLog_TriggerTest_' + replace(cast(newid() as nvarchar(max)), '-', '');

				set @DynSQL = 'create procedure dbo.' + @TestProcName + ' as select ServerDdlTriggerEnabled = 1;'
				exec (@DynSQL);
				set @DynSQL = 'drop procedure dbo.' + @TestProcName + ';'
				exec (@DynSQL);

				delete from app.DbSchemaLog where TargetObjectName = @TestProcName and ID > @MaxLogID
				if @@ROWCOUNT > 0
					select
						@ServerTriggerExists = 1
						,@ServerTriggerEnabled = 1
				else
					select
						@ServerTriggerExists = 0
						,@ServerTriggerEnabled = 0

			end try
			begin catch
				PRINT 'Error checking server scoped ddl-trigger: ' + ERROR_MESSAGE();
			end catch
			exec sp_updateextendedproperty 'DbSchemaLog', @TempTriggerType
		
			exec sys.sp_set_session_context 
				@key = N'DbSchemaLog', 
				@value = @TempDbSchemaLogSession
		end

	if @TriggerType is null 
		if @ServerTriggerExists = 1
			set @TriggerType = 'ServerDdlTrigger'
		else
			set @TriggerType = 'DatabaseDdlTrigger'

	if @TriggerType not in ('ServerDdlTrigger', 'DatabaseDdlTrigger')
		raiserror('Invalid @TriggerType: %s', 16, 10, @TriggerType)



	if @Enable = 1
		begin
			if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog_Verbosity')
				exec sp_updateextendedproperty 'DbSchemaLog_Verbosity', @Verbosity
			else
				exec sp_addextendedproperty 'DbSchemaLog_Verbosity', @Verbosity

			if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog_SessionEnforcementMode')
				exec sp_updateextendedproperty 'DbSchemaLog_SessionEnforcementMode', @SessionEnforcementMode
			else
				exec sp_addextendedproperty 'DbSchemaLog_SessionEnforcementMode', @SessionEnforcementMode


			if (select count(*) from app.DbSchemaLog) <= 0
				begin
					exec app.DbSchemaLog_InitAll
				end
			if @TriggerType = 'DatabaseDdlTrigger'
				begin
					select @DynSQL =
	'
	' + iif(@DatabaseTriggerExists = 1, 'ALTER', 'CREATE') + ' TRIGGER [Trigger_Add_DbSchemaLog]
	on database 
	for DDL_DATABASE_LEVEL_EVENTS 
	as
	begin
		set nocount on;
		if exists(select 1 from sys.extended_properties where class = 0 and name = ''DbSchemaLog'' and value = ''DatabaseDdlTrigger'')
			begin			
				declare @EventData xml = eventdata()
				begin try
					exec app.DbSchemaLog_AddDdlEventDataToLog @EventData
				end try
				begin catch            
				end catch    
				set @EventData = null
			end
	end
	'
					print 'Creating database scoped DDL-trigger for DbSchema log...';
					exec (@DynSQL)
					exec ('enable trigger [Trigger_Add_DbSchemaLog] on database')
				
					if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog')
						exec sp_updateextendedproperty 'DbSchemaLog', @TriggerType
					else
						exec sp_addextendedproperty 'DbSchemaLog', @TriggerType
				
					print '';
					print '--------------------------------------------------------------------------------------------------------------------------------------------------------';
					print 'WARNING!'
					print '--------------------------------------------------------------------------------------------------------------------------------------------------------';
					print 'Database-scoped DDL triggers can be automatically disabled by external tools (e.g. schema comparison tools, database designers, or deployment pipelines).';
					print 'As a result, schema changes may not be consistently logged.';
					print 'For reliable auditing, consider using a server-scoped DDL trigger instead by using `exec [app].[DbSchemaLog_Enable] @TriggerType = ''ServerDdlTrigger''`';
					print '--------------------------------------------------------------------------------------------------------------------------------------------------------';
					print ''
				end
			else if @TriggerType = 'ServerDdlTrigger'
				begin
					if @ServerTriggerExists = 0
						begin
							set @DynSQL = 
N'CREATE TRIGGER [ServerTrigger_Add_DbSchemaLog]
ON ALL SERVER
FOR DDL_DATABASE_LEVEL_EVENTS
AS
BEGIN
	SET NOCOUNT ON;
	if SESSION_CONTEXT(N''DbSchemaLog'') = ''Disable'' return ;
	DECLARE @EventData XML = EVENTDATA();

	DECLARE @DbName sysname =
		@EventData.value(''(/EVENT_INSTANCE/DatabaseName)[1]'', ''sysname'');
    
	IF @DbName IS NULL 
		OR @DbName = '''' 
		OR DB_ID(@DbName) IS NULL 
		OR DB_ID(@DbName) <= 4
		RETURN;

	DECLARE @stmt nvarchar(max) =
		N''USE '' + QUOTENAME(@DbName) + N'';
			if exists(select 1 from sys.extended_properties where class = 0 and name = ''''DbSchemaLog'''' and value = ''''ServerDdlTrigger'''')
				exec app.DbSchemaLog_AddDdlEventDataToLog @EventData;''

	EXEC sp_executesql
		@stmt,
		N''@EventData xml'',
		@EventData;
END
';			
							print 'Creating server scoped DDL-trigger for DbSchema log...';
							begin try
								exec (@DynSQL);
								exec ('ENABLE TRIGGER [ServerTrigger_Add_DbSchemaLog] ON ALL SERVER;')
							end try
							begin catch
								print 'Error while creating server-level DDL trigger: ' + ERROR_MESSAGE();
								print 'This is usually due to insufficient permissions. Please ask an administrator to create the following trigger:';
								print '';
								exec app.PrintMax @DynSQL;
								print 'go';
								print 'enable trigger [ServerTrigger_Add_DbSchemaLog] on all server;';
								print 'go';
								throw;
							end catch
						
						
							if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog')
								exec sp_updateextendedproperty 'DbSchemaLog', @TriggerType;
							else
								exec sp_addextendedproperty 'DbSchemaLog', @TriggerType;
						end
					else
						begin
							-- Trigger already exists	
							print 'Using existing server scoped DDL-trigger for DbSchema log...';
							if @ServerTriggerEnabled = 0
								raiserror('Server scoped DDL-trigger for DbSchema exists but it is disabled. It must be enabled for DbSchema log to work as expected. Aborting!', 16, 10)
							if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog')
								exec sp_updateextendedproperty 'DbSchemaLog', @TriggerType;
							else
								exec sp_addextendedproperty 'DbSchemaLog', @TriggerType;
							if @ServerTriggerEnabled = 0
								raiserror('Server scoped DDL-trigger for DbSchema exists but it is disabled. It must be enabled for DbSchema log to work as expected.', 16, 10);
						end
				
					if exists(select 1 from sys.triggers where name = 'Trigger_Add_DbSchemaLog' and parent_class = 0)
						begin
							print 'Dropping database scoped DDL-trigger for DbSchema log...';
							exec ('drop trigger [Trigger_Add_DbSchemaLog] ON DATABASE');
						end
				end
			print 'DbSchemaLog is enabled.';
		end
	else
		begin
			if exists(select 1 from sys.triggers where name = 'Trigger_Add_DbSchemaLog' and parent_class = 0)
				begin
					print 'Dropping database scoped DDL-trigger for DbSchema log...';
					exec ('drop trigger [Trigger_Add_DbSchemaLog] ON DATABASE')
				end

		
		
			set @TriggerType = 'Disabled'
			if exists(select 1 from sys.extended_properties where class = 0 and name = 'DbSchemaLog')
				exec sp_updateextendedproperty 'DbSchemaLog', @TriggerType
			else
				exec sp_addextendedproperty 'DbSchemaLog', @TriggerType
			print 'DbSchemaLog is disabled.';
		end
end try
begin catch
	throw;
end catch

GO
