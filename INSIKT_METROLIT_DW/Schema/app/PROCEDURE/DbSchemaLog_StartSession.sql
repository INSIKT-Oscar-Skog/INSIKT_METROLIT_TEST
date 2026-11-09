SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[DbSchemaLog_StartSession]
(
	@Ticket nvarchar(64) = null -- Issue/ticket reference (for example a Jira ticket number)
	,@Description nvarchar(max) = null -- Give the session a good description
	,@SessionId int = null -- Reopen/take ownership of this session.
	,@LoginName nvarchar(128) = null -- Start/continue or take over session as this login. Default is current login (suser_name())
	,@IncludeChangesSinceLogId int = null -- Move all log posts without a session reference made by user @LoginName since DbSchemaLog-ID, 0 = All "my" changes since my last session. 
) as
set nocount on;
declare @Message nvarchar(max);
begin try
	if @LoginName is null or ltrim(rtrim(@LoginName)) = ''
		set @LoginName = suser_name();

	if @SessionId is not null
		begin
			--
			-- Öppna eller ta äkarskap över en befintlig session.
			--
			if not exists(select 1 from app.DbSchemaLog_Sessions where ID = @SessionId)
				raiserror('Unable to reopen or to change ownership of session because no session with ID = %i exists. Execute this procedure without @SessionId to create a new session.', 16, 10, @SessionId)

			if exists(
				select
					*
				from
					app.DbSchemaLog_Sessions s
				where
					LoginName = @LoginName
					and IsActive = 1
					and ID <> @SessionId
			)
				raiserror('Unable to reopen or to change ownership of session with ID = %i because user %s already have an active session.', 16, 10, @SessionId, @LoginName)

			update app.DbSchemaLog_Sessions set
				LoginName = @LoginName
				,CompletedAt = null
				,Ticket = isnull(@Ticket, Ticket)
				,Description = isnull(@Description, Description)
			where
				ID = @SessionId

			raiserror('Session with ID = %i updated. All schema changes made by user %s will be connected to this session.', 0, 0, @SessionId, @LoginName)
		end
	else
		begin
			--
			-- Starta en ny session
			--
			select 
				@Message = isnull(@Message, N'')
					+ N'SessionID: ' + cast(s.ID as nvarchar(max)) 
					+ isnull(N', StartedAt: ' + format(dateadd(minute, datediff(minute, getutcdate(), getdate()), s.StartedAt), 'yyyy-MM-dd HH:mm') , N'')
					+ isnull(N', Ticket: ' + s.Ticket , N'')
					+ isnull(N', Description: ' + s.Description , N'')
					+ nchar(13) + nchar(10)
			from
				app.DbSchemaLog_Sessions s
			where
				LoginName = @LoginName
				and IsActive = 1

			if @@rowcount > 0
				begin
					set @Message = nchar(13) + nchar(10) + nchar(13) + nchar(10)
						+ N'Active session:' + nchar(13) + nchar(10) 
						+ @Message + nchar(13) + nchar(10)
						+ 'Use ''exec app.DbSchemaLog_EndSession'' to end your previous session.'
					raiserror('Unable to start a new session because you already have an active session.%s', 16, 10, @Message)
				end

			insert into app.DbSchemaLog_Sessions
			(
				LoginName
				,Ticket
				,Description
			)
			select
				LoginName = @LoginName
				,Ticket = @Ticket
				,Description = @Description
			set @SessionId = SCOPE_IDENTITY()

			raiserror('Session with ID = %i created. All schema changes made by user %s will be connected to this session.', 0, 0, @SessionId, @LoginName)
		end
	if @IncludeChangesSinceLogId is not null
		begin
			if @IncludeChangesSinceLogId = 0
				begin
					select
						@IncludeChangesSinceLogId = min(Id)
					from
						app.DbSchemaLog
					where
						LoginName = @LoginName
						and Id > 
						(
							select
								max(Id)
							from
								app.DbSchemaLog l
							where
								l.LoginName = @LoginName
								and l.SessionID is not null
						)
				end
			declare @MovedLogPosts int
			update app.DbSchemaLog set
				SessionId = @SessionId
			where
				SessionId is null
				and LoginName = @LoginName
				and ID >= @IncludeChangesSinceLogId
			set @MovedLogPosts = @@ROWCOUNT
			if @MovedLogPosts > 0
				begin
					print '  Moved the ' + cast(@MovedLogPosts as varchar(max)) + ' log posts to this session (select * from app.DbSchemaLog where SessionId = ' + cast(@SessionId as varchar(max)) + ')'
				end
			else
				begin
					print '  Warning: No log posts found without session made by login ' + @LoginName + isnull(' found with Id >= ' + cast(@IncludeChangesSinceLogId as nvarchar(max)), '')
				end
		end
end try
begin catch
	throw;
end catch

GO
