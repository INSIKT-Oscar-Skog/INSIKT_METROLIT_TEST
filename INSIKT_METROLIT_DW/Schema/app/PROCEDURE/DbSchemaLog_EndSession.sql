SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[DbSchemaLog_EndSession]
(
	@Ticket nvarchar(64) = null
	,@Description nvarchar(max) = null
	,@SessionID int = null
)
as
set nocount on;
declare @Message nvarchar(max)
begin try
	declare @CurrenLoginName nvarchar(128) = suser_name()
	if @SessionID is null
		begin
			select
				@SessionID = ID
			from
				app.DbSchemaLog_Sessions s
			where
				LoginName = @CurrenLoginName
				and IsActive = 1;
			if @@ROWCOUNT = 0
				raiserror(N'No active session found for user %s', 16, 10, @CurrenLoginName)
				
		end

	if exists(select 1 from app.DbSchemaLog_Sessions where ID = @SessionID and CompletedAt is not null)
		begin
			raiserror(N'Session %i is already ended.', 16, 10, @SessionID)
		end
	update app.DbSchemaLog_Sessions set
		CompletedAt = sysutcdatetime()
		,Ticket = isnull(@Ticket, Ticket)
		,Description = isnull(@Description, Description)
	where
		ID = @SessionID
	if @@rowcount = 0
		raiserror('No session with ID %i found.', 16, 10, @SessionID)


	select 
		@Message = 
			N'SessionID: ' + cast(s.ID as nvarchar(max)) 
			+ isnull(N', StartedAt: ' + format(dateadd(minute, datediff(minute, getutcdate(), getdate()), s.StartedAt), 'yyyy-MM-dd HH:mm') , N'')
			+ isnull(N', Ticket: ' + s.Ticket , N'')
			+ isnull(N', Description: ' + s.Description , N'')
			+ nchar(13) + nchar(10)
	from
		app.DbSchemaLog_Sessions s
	where
		ID = @SessionID

	raiserror('Ended - %s', 0, 0, @Message)
	set @Message = N'Affected objects in session' + char(13) + char(10)
	select 
		@Message = @Message +
			CONCAT('* ', l.ObjectType,' ', l.SchemaName,'.', l.ObjectName) + char(13) + char(10)
	from
		(
			select distinct
				ObjectType
				,SchemaName
				,ObjectName
			from
				app.DbSchemaLog
			where
				SessionId = @SessionID
		) l
		
	if @@ROWCOUNT > 0 and @Message <> ''
		begin
			exec app.PrintMax @Message
			print '--'
			print '-- TIP: To generate deploy script:'
			print '--   exec [app].[DbSchemaLog_GenerateDeployScript] ' + cast(@SessionID as nvarchar(max))
			print '--'
		end
	else
		raiserror('No affected objects in session.', 0, 0)
end try
begin catch
	throw;
end catch

GO
