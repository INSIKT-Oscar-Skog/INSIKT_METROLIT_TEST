SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [rs].[Projektinfo]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @Type nvarchar(4000), @ParamList nvarchar(4000), @ParentEventID int
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
set xact_abort, nocount on;
  
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    declare @Desc nvarchar(max) = concat('@INSIKT_FCProjectID ='	,@INSIKT_FCProjectID	 ,','
										 ,'@INSIKT_UserID ='			,@INSIKT_UserID			 ,','
										 ,'@INSIKT_UserName='		,@INSIKT_UserName		 ,','
										 ,'@INSIKT_LanguageID ='		,@INSIKT_LanguageID		 ,','
										 )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Projektinfo'
            ,@Description = @Desc

	select
		[FCProjectID] = fcp.[FCProjectID]
		,[Projektnummer] = p.[Code]
		,[Projektnamn] = fcp.[DisplayName]
		,[Projektledare] = fcp.Projektledare
	from [dw].[base_FCProject] fcp
		inner join [dw].[base_Projekt] p on 
			p.[ProjektID] = fcp.[ProjektID]
	where
		[FCProjectID] = @INSIKT_FCProjectID

    exec app.LogEventStop @EventIDStack = @EventIDStack out
    --------------------------------------------------------------------------
    -- Stop
    --------------------------------------------------------------------------
end try
begin catch
    --
    -- Roll back any transactions and log errors
    --
    if @TranCount = 0 and @@trancount > 0 rollback tran
    exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
    exec app.ReThrowError
end catch
GO
