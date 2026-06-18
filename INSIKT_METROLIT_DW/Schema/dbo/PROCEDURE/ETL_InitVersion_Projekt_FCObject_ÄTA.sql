SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt_FCObject_ÄTA]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCVersionID int
	,@FCProjectID int
	,@CopyComments bit = 0
	,@CopyDocuments bit = 0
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
			,@EventTitle = 'ETL InitVersion Projekt FCObject ÄTA'
			,@Description = ''

    
    declare @PrevFCVersionID int

	select
		@PrevFCVersionID = [PrevFCVersionID]
	from [insikt].[FCProject_Versions]
	where 
		[FCProjectID] = @FCProjectID
		and [FCVersionID] = @FCVersionID

	if @PrevFCVersionID is null
	begin
		raiserror('Det finns ingen föregående FCVersion för FCProjectID %i',16,10,@FCProjectID)
	end



	create table #FCObjectsToCopy
	(
		[FCObjectTypeID] int
		,[FCObjectID] int
		,[FCProjectID] int
		,[FCVersionID] int
		,primary key
		(
			[FCObjectTypeID]
			,[FCObjectID]
			,[FCProjectID]
			,[FCVersionID]
		)
	)

	

	insert into #FCObjectsToCopy
	(
		[FCObjectTypeID]
		,[FCObjectID]
		,[FCProjectID]
		,[FCVersionID]
	)

	select
		[FCObjectTypeID] = t.[ID]
		,[FCObjectID] = äta.[FCObjectID]
		,[FCProjectID] = äta.[FCProjectID]
		,[FCVersionID] = äta.[FCVersionID]
	-- select *
	from [insikt].[FCObject_ÄTA] äta
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectType] t on 
			t.[DWTable] = 'FCObject_ÄTA'
	where
		 [FCProjectID] = @FCProjectID
		 and [FCVersionID] = @PrevFCVersionID
		 
		 
	union all

	select
		[FCObjectTypeID] = t.[ID]
		,[FCObjectID] = ätaRader.[FCObjectID]
		,[FCProjectID] = ätaRader.[FCProjectID]
		,[FCVersionID] = ätaRader.[FCVersionID]	
	from [insikt].[FCObject_ÄTA_rader] ätaRader
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectType] t on 
			t.[DWTable] = 'FCObject_ÄTA_rader'	
	where
		 [FCProjectID] = @FCProjectID
		 and [FCVersionID] = @PrevFCVersionID




	declare @InsertedFCObject table
	(
		[FCObjectID] int
		,[PrevFCObjectID] int
	)

	merge into [INSIKT_METROLIT_SYS].[dbo].[FCObject] as target
	using #FCObjectsToCopy as source
	on 1 = 0
	when not matched then 
		insert ([FCObjectTypeID], [Name])
		values ([FCObjectTypeID], '-- FCObject stored in DW --')
	output
		inserted.[ID] as FCObjectID  -- New fcobjectid of the inserted row
		,source.[FCobjectID] as PrevFCObjectID  -- Old fcobjectid from the source table
	into @InsertedFCObject ([FCObjectID], [PrevFCObjectID]);

	select
		[FCObjectID]
		,[PRevFCObjectID]
	into #NewFCObject
	from @InsertedFCObject

	if @CopyComments = 1
	begin

		--
		-- Kopiera kommenterar
		--
		insert into [INSIKT_METROLIT_SYS].[dbo].[FCObjectComment]
		(
			[FCObjectID]
			,[Comment]
			,[Created]
			,[CreatedBy]
			,[Modified]
			,[ModifiedBy]
		)
		select
			[FCObjectID] = new.[FCObjectID]
			,[Comment] = fc.[Comment]
			,[Created] = fc.[Created]
			,[CreatedBy] = fc.[CreatedBy]
			,[Modified] = fc.[Modified]
			,[ModifiedBy] = fc.[ModifiedBy]
		from #NewFCObject new
			inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectComment] fc on 
				fc.[FCObjectID] = new.[PrevFCObjectID]

	end


	if @CopyDocuments = 1
	begin

		--
		-- Kopiera dokument
		--
		insert into [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument]
		(
			[FCObjectID]
			,[DocumentID]
		)
		select
			[FCObjectID] = new.[FCObjectID]
			,[DocumentID] = fd.[DocumentID]
		from #NewFCObject new
			inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fd on
				fd.[FCObjectID] = new.[PrevFCObjectID]

	end

	--
	-- Kopiera till fcobject-tabellerna
	--

	select
		[prevID] = [äta].[ID]
		,[FCObjectID] = [new].[FCObjectID]
		,[FCProjectID] = [äta].[FCProjectID]
		,[FCVersionID] = @FCVersionID --Sätt nya versionen
		,[CreatedByUserID] = [äta].[CreatedByUserID]
		,[CreatedDate] = [äta].[CreatedDate]
		,[ModifiedByUserID] = [äta].[ModifiedByUserID]
		,[ModifiedDate] = [äta].[ModifiedDate]
		,[IsExternal] = [äta].[IsExternal]
		,[IsDeleted] = [äta].[IsDeleted]
		,[Property_Nr] = [äta].[Property_Nr]
		,[Property_Namn] = [äta].[Property_Namn]
		,[Property_Beskrivning] = [äta].[Property_Beskrivning]
		,[Property_Aviserat_datum] = [äta].[Property_Aviserat_datum]
		,[Property_Besked_senast] = [äta].[Property_Besked_senast]
		,[Property_Besked_erhållet] = [äta].[Property_Besked_erhållet]
		,[Property_Status] = [äta].[Property_Status]
		,[Property_Nettosumma] = [äta].[Property_Nettosumma]
		,[Property_Debiterbart_belopp] = [äta].[Property_Debiterbart_belopp]
		,[Property_Utfall] = [äta].[Property_Utfall]
		,[Property_I_prognos] = [äta].[Property_I_prognos]
		,[Property_Upprättad_av] = [äta].[Property_Upprättad_av]
		,[Property_Upprättad] = [äta].[Property_Upprättad]
		,[Property_Reviderad] = [äta].[Property_Reviderad]
		,[Property_Typ_av_avvikelse] = [äta].[Property_Typ_av_avvikelse]
		,[Property_Tidsförlängning] = [äta].[Property_Tidsförlängning]
		,[Property_Förlängning_med_antal_dagar] = [äta].[Property_Förlängning_med_antal_dagar]
		,[Property_Beslutsstatus] = [äta].[Property_Beslutsstatus]
		,[Property_Utförandestatus] = [äta].[Property_Utförandestatus]
		,[Property_Ekonomistatus] = [äta].[Property_Ekonomistatus]
		,[Property_Beställare] = [äta].[Property_Beställare]
		,[Property_Underrättelse_gjord_till] = [äta].[Property_Underrättelse_gjord_till]
		,[Property_Datum_underrättelse_skickad] = [äta].[Property_Datum_underrättelse_skickad]
		,[Property_Underrättelse_per] = [äta].[Property_Underrättelse_per]
		,[Property_Besked_senast_beställare] = [äta].[Property_Besked_senast_beställare]
		,[Property_Orsak] = [äta].[Property_Orsak]
		,[Property_Förslag_till_åtgärd] = [äta].[Property_Förslag_till_åtgärd]
		,[Property_Position_läge_plats] = [äta].[Property_Position_läge_plats]
		,[Property_Vem_beställde] = [äta].[Property_Vem_beställde]
		,[Property_Datum_svar_på_beställning] = [äta].[Property_Datum_svar_på_beställning]
		,[Property_Skriftlig_beställning_mottagen] = [äta].[Property_Skriftlig_beställning_mottagen]
		,[Property_Debiteringsform] = [äta].[Property_Debiteringsform]
		,[Property_Bedömd_kostnad] = [äta].[Property_Bedömd_kostnad]
		,[Property_Offererat] = [äta].[Property_Offererat]
		,[Property_Avtalat] = [äta].[Property_Avtalat]
		,[Property_Fakturerat] = [äta].[Property_Fakturerat]
		,[Property_Intäktsjustering] = [äta].[Property_Intäktsjustering]
		,[Property_Fakturaunderlag] = [äta].[Property_Fakturaunderlag]
		,[Property_ÄTAtypID] = [äta].[Property_ÄTAtypID]
		,[Property_Skrivskyddad] = [äta].[Property_Skrivskyddad]
		,[Property_Fakt_Märke] = [äta].[Property_Fakt_Märke]
		,[Property_Kvar_att_fakturera] = [äta].[Property_Kvar_att_fakturera]
		,[Property_Anteckning] = [äta].[Property_Anteckning]
	into #ÄTA
	from #NewFCObject new
		inner join [insikt].[FCObject_ÄTA] äta on 
			äta.[FCObjectID] = new.[PrevFCObjectID]
	where
		ISNULL(äta.[IsDeleted], 0) = 0


	-- select [f].[ID],
	-- from [insikt].[FCObject_ÄTA] f


	declare @InsertedÄTA table
	(
		[ID] int
		,[PrevID] int
	)
	merge into [insikt].[FCObject_ÄTA] as target
	using #ÄTA as source
	on 1 = 0
	when not matched then 
		insert (
		[FCObjectID]
		,[FCProjectID]
		,[FCVersionID]
		,[CreatedByUserID]
		,[CreatedDate]
		,[ModifiedByUserID]
		,[ModifiedDate]
		,[IsExternal]
		,[IsDeleted]
		,[Property_Nr]
		,[Property_Namn]
		,[Property_Beskrivning]
		,[Property_Aviserat_datum]
		,[Property_Besked_senast]
		,[Property_Besked_erhållet] 
		,[Property_Status]
		,[Property_Nettosumma]
		,[Property_Debiterbart_belopp]
		,[Property_Utfall]
		,[Property_I_prognos]
		,[Property_Upprättad_av]
		,[Property_Upprättad]
		,[Property_Reviderad]
		,[Property_Typ_av_avvikelse]
		,[Property_Tidsförlängning] 
		,[Property_Förlängning_med_antal_dagar]
		,[Property_Beslutsstatus]
		,[Property_Utförandestatus] 
		,[Property_Ekonomistatus]
		,[Property_Beställare]
		,[Property_Underrättelse_gjord_till]
		,[Property_Datum_underrättelse_skickad]
		,[Property_Underrättelse_per]
		,[Property_Besked_senast_beställare]
		,[Property_Orsak]
		,[Property_Förslag_till_åtgärd]
		,[Property_Position_läge_plats]
		,[Property_Vem_beställde]
		,[Property_Datum_svar_på_beställning]
		,[Property_Skriftlig_beställning_mottagen]
		,[Property_Debiteringsform]
		,[Property_Bedömd_kostnad]
		,[Property_Offererat]
		,[Property_Avtalat]
		,[Property_Fakturerat]
		,[Property_Intäktsjustering]
		,[Property_Fakturaunderlag]
		,[Property_ÄTAtypID]
		,[Property_Skrivskyddad]
		,[Property_Fakt_Märke]
		,[Property_Kvar_att_fakturera]
		,[Property_Anteckning]
		)
		values 
		(
		[FCObjectID]
		,[FCProjectID]
		,[FCVersionID]
		,[CreatedByUserID]
		,[CreatedDate]
		,[ModifiedByUserID]
		,[ModifiedDate]
		,[IsExternal]
		,[IsDeleted]
		,[Property_Nr]
		,[Property_Namn]
		,[Property_Beskrivning]
		,[Property_Aviserat_datum]
		,[Property_Besked_senast]
		,[Property_Besked_erhållet] 
		,[Property_Status]
		,[Property_Nettosumma]
		,[Property_Debiterbart_belopp]
		,[Property_Utfall]
		,[Property_I_prognos]
		,[Property_Upprättad_av]
		,[Property_Upprättad]
		,[Property_Reviderad]
		,[Property_Typ_av_avvikelse]
		,[Property_Tidsförlängning] 
		,[Property_Förlängning_med_antal_dagar]
		,[Property_Beslutsstatus]
		,[Property_Utförandestatus] 
		,[Property_Ekonomistatus]
		,[Property_Beställare]
		,[Property_Underrättelse_gjord_till]
		,[Property_Datum_underrättelse_skickad]
		,[Property_Underrättelse_per]
		,[Property_Besked_senast_beställare]
		,[Property_Orsak]
		,[Property_Förslag_till_åtgärd]
		,[Property_Position_läge_plats]
		,[Property_Vem_beställde]
		,[Property_Datum_svar_på_beställning]
		,[Property_Skriftlig_beställning_mottagen]
		,[Property_Debiteringsform]
		,[Property_Bedömd_kostnad]
		,[Property_Offererat]
		,[Property_Avtalat]
		,[Property_Fakturerat]
		,[Property_Intäktsjustering]
		,[Property_Fakturaunderlag]
		,[Property_ÄTAtypID]
		,[Property_Skrivskyddad]
		,[Property_Fakt_Märke]
		,[Property_Kvar_att_fakturera]
		,[Property_Anteckning]
		)
	output
		inserted.[ID] as ID 
		,source.[PrevID] as PrevID
	into @InsertedÄTA ([ID], [PrevID]);

	select
		[ID]
		,[PrevID]
	into #NewÄTA
	from @InsertedÄTA

	insert into [insikt].[FCObject_ÄTA_rader]
	(
		[FCObjectID]
		,[FCProjectID]
		,[FCVersionID]
		,[CreatedByUserID]
		,[CreatedDate]
		,[ModifiedByUserID]
		,[ModifiedDate]
		,[IsExternal]
		,[IsDeleted]
		,[Property_Nr]
		,[Property_ÄTA]
		,[Property_Namn]
		,[Property_Beskrivning]
		,[Property_Konto]
		,[Property_Enhet]
		,[Property_Antal]
		,[Property_Enhetspris]
		,[Property_Nettosumma]
		,[Property_Debiterbart_belopp]
		,[Property_LinkedObjectReferenceID]
		,[Property_LinkedObjectTypeReferenceID]
		,[Property_Arvode]
		,[Property_Kategori]
		,[Property_StilÄTA]
		,[Property_Fakturanummer]
	)
	select
		[FCObjectID] = new.[FCObjectID]
		,[FCProjectID] = ätaRader.[FCProjectID]
		,[FCVersionID] = @FCVersionID --Sätt nya versionen
		,[CreatedByUserID] = ätaRader.[CreatedByUserID]
		,[CreatedDate] = ätaRader.[CreatedDate]
		,[ModifiedByUserID] = ätaRader.[ModifiedByUserID]
		,[ModifiedDate] = ätaRader.[ModifiedDate]
		,[IsExternal] = ätaRader.[IsExternal]
		,[IsDeleted] = ätaRader.[IsDeleted]
		,[Property_Nr] = ätaRader.[Property_Nr]
		,[Property_ÄTA] = äta.[ID]
		,[Property_Namn] = ätaRader.[Property_Namn]
		,[Property_Beskrivning] = ätaRader.[Property_Beskrivning]
		,[Property_Konto] = ätaRader.[Property_Konto]
		,[Property_Enhet] = ätaRader.[Property_Enhet]
		,[Property_Antal] = ätaRader.[Property_Antal]
		,[Property_Enhetspris] = ätaRader.[Property_Enhetspris]
		,[Property_Nettosumma] = ätaRader.[Property_Nettosumma]
		,[Property_Debiterbart_belopp] = ätaRader.[Property_Debiterbart_belopp]
		,[Property_LinkedObjectReferenceID] = ätaRader.[Property_LinkedObjectReferenceID]
		,[Property_LinkedObjectTypeReferenceID] = ätaRader.[Property_LinkedObjectTypeReferenceID]
		,[Property_Arvode] = ätaRader.[Property_Arvode]
		,[Property_Kategori] = ätaRader.[Property_Kategori]
		,[Property_StilÄTA] = ätaRader.[Property_StilÄTA]
		,[Property_Fakturanummer] = ätaRader.[Property_Fakturanummer]
	from #NewFCObject new
		inner join [insikt].[FCObject_ÄTA_rader] ätaRader on 
			ätaRader.[FCObjectID] = new.[prevFCObjectID] 
		left join #NewÄTA äta on 
			äta.[PrevID] = ätaRader.[Property_ÄTA]
	where
		ISNULL(ätaRader.[IsDeleted], 0) = 0


	-- select * from [insikt].[FCObject_ÄTA_rader]


    --
	-- Uppdaterar ÄTAID i ÄTA Kostnader och ÄTA Tider så de pekar på rätt ÄTA (Versionen vi just skapade)
	--
	update äk
	set 
		Property_ÄTAID = äta.ID
	from 
		insikt.FCObject_ÄTA_Kostnader äk
		inner join #NewÄTA äta on 
		äta.[PrevID] = äk.Property_ÄTAID

	update ät
	set 
		Property_ÄTAID = äta.ID
	from 
		insikt.FCObject_ÄTA_Tider ät
		inner join #NewÄTA äta on 
		äta.[PrevID] = ät.Property_ÄTAID
	

	

	-- Sen kör vi en processAdd_ÄTA så den går till prognos som då gör den beräkningen

	insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,FCVersionID,ProcessAdd_ÄTA)
			select 
				FCProjectID = @FCProjectID
				,FCVersionID = @FCVersionID
				,ProcessAdd_ÄTA = 1

	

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
