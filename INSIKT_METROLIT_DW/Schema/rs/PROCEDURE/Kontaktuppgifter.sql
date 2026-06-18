SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO















-- exec [rs].[ÄTA_Formulär] @INSIKT_FCProjectID = 221,@INSIKT_FCObjectID = null ,@INSIKT_FCObjectDwID = 36,@INSIKT_UserID = null,@INSIKT_UserName = null,@INSIKT_LanguageID = null

CREATE procedure [rs].[Kontaktuppgifter]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_FCObjectID int = null
	,@INSIKT_FCObjectDwID int = null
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
    declare @Desc nvarchar(max) = concat('@INSIKT_FCProjectID='	,@INSIKT_FCProjectID	 ,','
										 ,'@INSIKT_FCObjectID='		,@INSIKT_FCObjectID		 ,','
										 ,'@INSIKT_FCObjectDwID='	,@INSIKT_FCObjectDwID	 ,','
										 ,'@INSIKT_UserID='			,@INSIKT_UserID			 ,','
										 ,'@INSIKT_UserName='		,@INSIKT_UserName		 ,','
										 ,'@INSIKT_LanguageID='		,@INSIKT_LanguageID		 ,','
										 )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Kontaktuppgifter'
            ,@Description = @Desc

	-- TEST declare @INSIKT_FCProjectID int = 290


	select distinct
		[KategoriID] = f.KategoriID
		,[Kategori] = kategori.[Namn]
		,[Disciplin] = disciplin.[Namn]
		,[Namn] = f.[Namn]
		,[Telefonnummer] = f.[Telefonnummer]
		,[Epost] = f.[Epost]
		,[KundLeverantör] = isnull(lev.DisplayName, kund.Displayname)
		,[Organisationsnummer] = stuff(isnull(lev.[Organisationsnummer], kund.[Organisationsnummer]), 7, 0, '-')
	from 
		[insikt].[FCObject_Kontaktuppgifter] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [insikt].[FCObject_Kontaktuppgifter_Disciplin] disciplin on
			disciplin.[ID] = f.[DisciplinID]
		inner join [insikt].[FCObject_Kontaktuppgifter_Kategori] kategori on
			kategori.[ID] = f.[KategoriID]
		left join [dw].[base_Leverantör] lev on	
			f.Kund_LeverantörID > 0
			and lev.LeverantörID = f.Kund_LeverantörID
		left join [dw].[base_Kund] kund on	
			f.Kund_LeverantörID < 0
			and kund.KundID = abs(f.Kund_LeverantörID)
	where
		f.FCProjectID = @INSIKT_FCProjectID
		and isnull(f.IsDeleted,0) = 0
	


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
