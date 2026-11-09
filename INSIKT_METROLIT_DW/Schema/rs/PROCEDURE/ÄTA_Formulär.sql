SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO















-- exec [rs].[ÄTA_Formulär] @INSIKT_FCProjectID = 221,@INSIKT_FCObjectID = null ,@INSIKT_FCObjectDwID = 36,@INSIKT_UserID = null,@INSIKT_UserName = null,@INSIKT_LanguageID = null

CREATE procedure [rs].[ÄTA_Formulär]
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


	select distinct
		[ID] = f.[ID]
		,[FCObjectID] = f.[FCObjectID]
		,[FCProjectID] = f.[FCProjectID]
		,[Projektnamn] = fcp.[DisplayName]
		,[Nr] = f.[Property_Nr]
		,[Namn] = f.[Property_Namn]
		,[Beskrivning] = f.[Property_Beskrivning] 
		,[Datum] = f.[Property_Aviserat_datum] 
		,[Besked senast] = f.[Property_Besked_senast]
		,[Besked erhållet] = f.[Property_Besked_erhållet]
		,[Status] = ppv.[VisibleName]
		,[Nettosumma] = f.[Property_Nettosumma] 
		,[Debiterbart belopp] = f.[Property_Debiterbart_belopp] 
		,[Upprättad av] = anst.DisplayName --usg.[FullName] --f.Property_Upprättad_av 
		,[Upprättad] = f.[Property_Upprättad]
		,[Reviderad] = f.[Property_Reviderad]
		,[Typ av avvikelse] = ppv1.[VisibleName]
		,[Tidsförlängning] = ppv2.[VisibleName]
		,[Förlängning med antal dagar] = f.Property_Förlängning_med_antal_dagar
		,[Beslutsstatus] = ppv3.[VisibleName]
		,[Utförandestatus] = ppv4.[VisibleName]
		,[Ekonomistatus] = ppv5.[VisibleName]
		,[Beställare] = kBeställare.[Name]
		,[Underrättelse gjord till] = UnderrättelseGjordTill.Namn --f.Property_Underrättelse_gjord_till--kUnderrättelseGjordTill.[Name]
		,[Datum underrättelse skickad] = f.[Property_Datum_underrättelse_skickad]
		,[Underrättelse per] = ppv6.[VisibleName]
		,[Besked senast beställare] = f.[Property_Besked_senast_beställare]
		,[Orsak] = ppv7.[VisibleName]
		,[Förslag till åtgärd] = f.[Property_Förslag_till_åtgärd]
		,[Position/Läge/Plats] = f.[Property_Position_läge_plats]
		,[Vem beställde] = vemBeställde.Namn  --kVemBeställde.[Name]
		,[Datum svar på beställning] = f.[Property_Datum_svar_på_beställning]
		,[Skriftlig beställning mottagen] = ppv8.[VisibleName]
		,[Debiteringsform] = ppv9.[VisibleName]
		,[Bedömd kostnad] = f.[Property_Bedömd_kostnad]
		,[Offererat] = f.[Property_Offererat]
		,[Avtalat] = f.[Property_Avtalat]
		,[Fakturerat] = f.[Property_Fakturerat]
		,[Kvar att fakturera] = f.[Property_Kvar_att_fakturera]
		,[Intäktjustering] = f.[Property_Intäktsjustering]
		,[Fakturaunderlag] = f.[Property_Fakturaunderlag]
		,[Beställning gjord datum] = f.[Property_Beställning_gjord_datum]
		,[Besked] = f.Property_Besked
	
		--select *
	from [insikt].[FCObject_ÄTA] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		left join [dw].[base_kund] kBeställare on
			kBeställare.Code = f.Property_Beställare
		--left join [dw].[base_kund] kUnderrättelseGjordTill on
		--	kUnderrättelseGjordTill.Code = f.Property_Underrättelse_gjord_till
		left join [dw].[base_kund] kVemBeställde on
			kVemBeställde.Code = f.Property_Vem_beställde
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv on
			ppv.ValueString = f.Property_Status
			and ppv.FCObjectPropertyID = 8
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv1 on
			ppv1.ValueString = f.Property_Typ_av_avvikelse
			and ppv1.FCObjectPropertyID = 200	
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv2 on
			ppv2.ValueString = f.Property_Tidsförlängning
			and ppv2.FCObjectPropertyID = 201
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv3 on
			ppv3.ValueString = f.Property_Beslutsstatus
			and ppv3.FCObjectPropertyID = 203
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv4 on
			ppv4.ValueString = f.Property_Utförandestatus
			and ppv4.FCObjectPropertyID = 204
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv5 on
			ppv5.ValueString = f.Property_Ekonomistatus
			and ppv5.FCObjectPropertyID = 205
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv6 on
			ppv6.ValueString = f.Property_Underrättelse_per
			and ppv6.FCObjectPropertyID = 209
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv7 on
			ppv7.ValueString = f.Property_Orsak
			and ppv7.FCObjectPropertyID = 211
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv8 on
			ppv8.ValueString = f.Property_Skriftlig_beställning_mottagen
			and ppv8.FCObjectPropertyID = 216
		left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv9 on
			ppv9.ValueString = f.Property_Debiteringsform
			and ppv9.FCObjectPropertyID = 217
		--inner join [INSIKT_METROLIT_SYS].dbo.UserSecurityGroup usg on
		--	usg.UserID = f.Property_Upprättad_av
		left join dw.base_Anställd anst on
			anst.AnställdID = f.Property_Upprättad_av
		left join [INSIKT_METROLIT_DW].insikt.FCobject_kontaktuppgifter UnderrättelseGjordTill on
			UnderrättelseGjordTill.FCProjectID = f.FCProjectID
			and UnderrättelseGjordTill.ID = f.Property_Underrättelse_gjord_till
		left join [INSIKT_METROLIT_DW].insikt.FCobject_kontaktuppgifter vemBeställde on
			vemBeställde.FCProjectID = f.FCProjectID
			and vemBeställde.ID = f.Property_Vem_beställde
			
			
	
		
	where
		f.[ID] = @INSIKT_FCObjectDwID
		--or 
		--(
		--	f.[FCProjectID] = @INSIKT_FCProjectID
			
		--)

		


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
