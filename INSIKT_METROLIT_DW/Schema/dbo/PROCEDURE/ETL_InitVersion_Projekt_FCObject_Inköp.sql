SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt_FCObject_Inköp]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCVersionID int
	,@FCProjectID int
	,@CopyComments bit = 1
	,@CopyDocuments bit = 1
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
	
declare @LogDescription nvarchar(4000) = CONCAT(@FCVersionID, '')
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'ETL InitVersion Projekt FCObject Inköp'
			,@Description = @LogDescription

	--declare @FCProjectID int = 3, @FCVersionID int  = 1006, @CopyComments bit = 1, @CopyDocuments bit = 1

	declare @PrevFCVersionID int

	select
		@PrevFCVersionID = [PrevFCVersionID]
	from [insikt].[FCProject_Versions]
	where 
		[FCProjectID] = @FCProjectID
		and [FCVersionID] = @FCVersionID

	if @PrevFCVersionID is null
	begin
		print 'No previous version found'
		return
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
		,[FCObjectID] = inköp.[FCObjectID]
		,[FCProjectID] = inköp.[FCProjectID]
		,[FCVersionID] = inköp.[FCVersionID]
	from [insikt].[FCObject_Inköp] inköp
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectType] t on 
			t.[DWTable] = 'FCObject_Inköp'
	where
		 [FCProjectID] = @FCProjectID
		 and [FCVersionID] = @PrevFCVersionID
		 
		 
	union all
	
	select
		[FCObjectTypeID] = t.[ID]
		,[FCObjectID] = inköpRader.[FCObjectID]
		,[FCProjectID] = inköpRader.[FCProjectID]
		,[FCVersionID] = inköpRader.[FCVersionID]	
	from [insikt].[FCObject_Inköp_rader] inköpRader
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectType] t on 
			t.[DWTable] = 'FCObject_Inköp_rader'	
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

	-- select * into dw.NewFCObject from #NewFCObject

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
		[FCObjectID] = new.[FCObjectID]
		,[FCProjectID] = inköp.[FCProjectID]
		,[FCVersionID] = @FCVersionID --Sätt nya versionen
		,[CreatedByUserID] = inköp.[CreatedByUserID]
		,[CreatedDate] = inköp.[CreatedDate]
		,[ModifiedByUserID] = inköp.[ModifiedByUserID]
		,[ModifiedDate] = inköp.[ModifiedDate]
		,[IsExternal] = inköp.[IsExternal]
		,[IsDeleted] = inköp.[IsDeleted]
		,[Property_Kontogruppering] = inköp.[Property_Kontogruppering]
		,[Property_KontoID] = inköp.[Property_KontoID]
		,[Property_Konto_DisplayName] = inköp.[Property_Konto_DisplayName]
		,[Property_Målpris] = inköp.[Property_Målpris]
		,[Property_Kalkyl] = inköp.[Property_Kalkyl]
		,[Property_Avser] = inköp.[Property_Avser]
		,[Property_Inköpspris] = inköp.[Property_Inköpspris]
		,[Property_Inköpsvinst] = inköp.[Property_Inköpsvinst]
		,[PrevID] = inköp.[ID]
	into #Inköp
	from #NewFCObject new
		inner join [insikt].[FCObject_Inköp] inköp on 
			inköp.[FCObjectID] = new.[PrevFCObjectID]
	where
		ISNULL(inköp.[IsDeleted], 0) = 0

	declare @InsertedInköp table
	(
		[ID] int
		,[PrevID] int
	)

	merge into [insikt].[FCObject_Inköp] as target
	using #Inköp as source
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
		,[Property_Kontogruppering] 
		,[Property_KontoID] 
		,[Property_Konto_DisplayName] 
		,[Property_Målpris] 
		,[Property_Kalkyl] 
		,[Property_Avser]
		,[Property_Inköpspris] 
		,[Property_Inköpsvinst] 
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
		,[Property_Kontogruppering] 
		,[Property_KontoID] 
		,[Property_Konto_DisplayName] 
		,[Property_Målpris] 
		,[Property_Kalkyl] 
		,[Property_Avser]
		,[Property_Inköpspris] 
		,[Property_Inköpsvinst]  
		)
	output
		inserted.[ID] as ID 
		,source.[PrevID] as PrevID
	into @InsertedInköp ([ID], [PrevID]);

	select
		[ID]
		,[PrevID]
	into #NewInköp
	from @InsertedInköp


	insert into [insikt].[FCObject_Inköp_rader]
	(		
		[FCObjectID],
		[FCProjectID],
		[FCVersionID],
		[CreatedByUserID],
		[CreatedDate],
		[ModifiedByUserID],
		[ModifiedDate],
		[IsExternal],
		[IsReadOnly],
		[IsDeleted],
		[Property_Inköp],
		[Property_InköpsnummerID],
		[Property_LeverantörID],
		[Property_Mål_procent],
		[Property_Avser],
		[Property_Inköpspris],
		[Property_Inköpsvinst],
		[Property_I_prognos],
		[Property_Källa],
		[Property_Kontakt_Leverantör],
		[Property_Ansvarig_inköp],
		[Property_Förfrågan_skickad],
		[Property_Svar_senast],
		[Property_förfrågan_klar],
		[Property_Förfrågan_senast],
		[Property_Inköp_senast],
		[Property_Inköp_klart],
		[Property_Notering_rader],
		[Property_Status],
		[Property_Vinst_procent],
		[Property_Avser_köp_av] 
	)
	select
		[FCObjectID] = new.[FCObjectID]
		,[FCProjectID] = inköpRader.[FCProjectID]
		,[FCVersionID] = @FCVersionID --Sätt nya versionen
		,[CreatedByUserID] = inköpRader.[CreatedByUserID]
		,[CreatedDate] = inköpRader.[CreatedDate]
		,[ModifiedByUserID] = inköpRader.[ModifiedByUserID]
		,[ModifiedDate] = inköpRader.[ModifiedDate]
		,[IsExternal] = inköpRader.[IsExternal]
		,[IsReadOnly] =inköpRader.IsReadOnly
		,[IsDeleted] = inköpRader.[IsDeleted]
		,[Property_Inköp] = inköp.ID
        ,[Property_InköpsnummerID] = inköpRader.Property_InköpsnummerID
        ,[Property_LeverantörID] = inköpRader.Property_LeverantörID
        ,[Property_Mål_procent] = inköpRader.Property_Mål_procent
        ,[Property_Avser] = inköpRader.Property_Avser
        ,[Property_Inköpspris] = inköpRader.Property_Inköpspris
        ,[Property_Inköpsvinst] = inköpRader.Property_Inköpsvinst
        ,[Property_I_prognos] = inköprader.Property_I_prognos
        ,[Property_Källa] = inköpRader.Property_Källa
        ,[Property_Kontakt_Leverantör] = inköpRader.Property_Kontakt_Leverantör
        ,[Property_Ansvarig_inköp] = inköpRader.Property_Ansvarig_inköp
        ,[Property_Förfrågan_skickad] = inköpRader.Property_Förfrågan_skickad
        ,[Property_Svar_senast] = inköpRader.Property_Svar_senast
        ,[Property_förfrågan_klar] = inköpRader.Property_förfrågan_klar
        ,[Property_Förfrågan_senast] = inköpRader.Property_Förfrågan_senast
        ,[Property_Inköp_senast] = inköpRader.Property_Inköp_senast
		,[Property_Inköp_klart] = inköpRader.Property_Inköp_klart
        --,[Property_Inköp_start] = inköpRader.Property_Inköp_start
        ,[Property_Notering_rader] = inköpRader.Property_Notering_rader
        ,[Property_Status] = inköpRader.Property_Status
        ,[Property_Vinst_procent] = inköpRader.Property_Vinst_procent
		,[Property_Avser_köp_av] = inköpRader.Property_Avser_köp_av
	from #NewFCObject new
		inner join [insikt].[FCObject_Inköp_rader] inköpRader on 
			inköpRader.[FCObjectID] = new.[prevFCObjectID] 
		left join #NewInköp inköp on 
			inköp.[PrevID] = inköpRader.[Property_Inköp]
	where
		ISNULL(inköpRader.[IsDeleted], 0) = 0

	


	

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
