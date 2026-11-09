SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[File_Uploaded]
(
	@FileID int
	,@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null	
	--,@FCProjectID int = null
)
as

--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount


begin try
	--------------------------------------------------------------------------
	-- Start
	--------------------------------------------------------------------------

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'Hantera filuppladdning'
			,@Description = ''
					
	declare @fileUploadTypeID int
	select 
		@fileUploadTypeID = FileTypeID
	--select *
	from
	 [INSIKT_METROLIT_SYS].dbo.FileUpload
	where
		ID = @FileID	

	drop table if exists insikt.xxxxx_Filuppladdning
	select 
		FileUploaded = 'Japp'
		,FileID = @FileID
		--,FCProject = @FCProjectID
	into insikt.xxxxx_Filuppladdning

	--select *from insikt.xxxxx_Filuppladdning
	
	if @fileUploadTypeID = 1 --Wikells
		begin
			exec [insikt].[File_Uploaded_ProjektKalkylfil]
				@FileID = @FileID
				,@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack
				--,@FCProjectID = @FCProjectID
			--select 1
		end

	SELECT 1 as Status, 'OK' as Message	

	exec app.LogEventStop @EventIDStack = @EventIDStack out
	-- Stop
	--------------------------------------------------------------------------
	
end try
begin catch	
	--
	-- Rulla tillbaka eventualla transaktioner startade i den här procedurn och logga fel.
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end CATCH
GO
