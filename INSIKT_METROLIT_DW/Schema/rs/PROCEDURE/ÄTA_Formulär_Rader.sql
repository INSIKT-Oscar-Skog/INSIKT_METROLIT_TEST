SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- exec [rs].[ÄTA_Formulär] @INSIKT_FCProjectID = 221,@INSIKT_FCObjectID = null ,@INSIKT_FCObjectDwID = 36,@INSIKT_UserID = null,@INSIKT_UserName = null,@INSIKT_LanguageID = null

CREATE procedure [rs].[ÄTA_Formulär_Rader]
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
            ,@EventTitle = 'RS: ÄTA'
            ,@Description = @Desc

	--;with byggdag as
	--(
	--	select
	--		[FCProjectID]
	--		,[Datum] = [Property_Datum]
	--		,[Byggdag] = ROW_NUMBER() over (partition by [FCProjectID] order by [Property_Datum])
	--	from [insikt].[FCObject_Dagbok]
	--	where
	--		[FCProjectID] = @INSIKT_FCProjectID
	--		and ISNULL([IsDeleted], 0) = 0
	--)


	select --distinct
		[Kategori] = ppv2.[VisibleName]
		,[ÄTA] = ÄTArader.[Property_ÄTA]
		,[BeskrivningRader] = ÄTArader.[Property_Beskrivning]
		,[Rubrik] = ÄTArader.[Property_Namn]
		,[Fakturanummer] = ÄTArader.[Property_Fakturanummer]
		,[Enhet] = ppv1.[VisibleName]
		,[Antal] = ÄTArader.[Property_Antal]
		,[Enhetspris] = ÄTArader.[Property_Enhetspris]
		,[Nettosumma] = ÄTArader.[Property_Nettosumma]
		,[Arvode] = ÄTArader.[Property_Arvode]
		,[Debiterbart belopp rader] = ÄTArader.[Property_Debiterbart_belopp] --Debiterbart belopp rader
		,[Datum] = f.[Property_Aviserat_datum]
		--select *
	from [insikt].[FCObject_ÄTA] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [insikt].[FCObject_ÄTA_rader] ÄTArader on
			ÄTArader.[Property_ÄTA] = f.[ID]
		left join dw.[dim_Resultatkonto_Projekt] konto on
			konto.KontoID = ÄTArader.[Property_Konto]
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv1 on
			ppv1.ValueString = ÄTArader.[Property_Enhet]
			and ppv1.FCObjectPropertyID = 19 --Enhet
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv2 on
			ppv2.ValueString = ÄTArader.[Property_Kategori]
			and ppv2.FCObjectPropertyID = 277 --Kategori
		--where ÄTArader.FCProjectID = 8 and ÄTArader.Property_ÄTA = 19

		
	
	where
		f.[ID] = @INSIKT_FCObjectDwID
		and ISNULL(ÄTArader.IsDeleted,0) = 0
		and ISNULL(ppv1.IsDeleted,0) = 0 --Lagt till då det skapades dubbletter av rader pga enheter som tagits bort men som har samma ID /OM
		--or 
		--(
		--	f.[FCProjectID] = @INSIKT_FCProjectID
		--	
		--)
	


	--select * From dw.[dim_Resultatkonto_Projekt]
	--select * from INSIKT_RO_DW.dw.dim_Konto_Projekt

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
