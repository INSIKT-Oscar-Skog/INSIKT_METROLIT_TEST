SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt_FCObject_JusteradProjektKalkyl]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCVersionID int
	,@FCProjectID int
	,@CopyComments bit = 0
	,@CopyDocuments bit = 0
	,@reloadInit bit = 0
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
			,@EventTitle = 'ETL InitVersion Projekt FCObject JusteradProjektKalkyl'
			,@Description = ''

    
    --Hämta ut föregående kalkylversion och i det här fallet PrevFCVersionID

	drop table if exists #FCObject_JusteradProjektKalkyl_fgv
	drop table if exists #FCObjectsToCopy

	--declare @FCProjectID int = 8
	--declare @FCVersionID int = 1001
	--declare @reloadInit bit = 0


	declare @PrevFCVersionID int = 
	(
		select 
			[PrevFCVersionID]
		from [insikt].[FCProject_Versions]
		where 
			[FCProjectID] = @FCProjectID
	)	


	if @PrevFCVersionID is null -- Vi kör en raiseerror här också. etl_fact_projekt_budget kör över till prognos när filen laddas upp. 
	begin
		raiserror('Det finns ingen föregående FCVersion för FCProjectID %i',16,10,@FCProjectID)
	end

	
	if exists (select 1 from [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl jpk where jpk.FCProjectID = @FCProjectID and jpk.FCVersionID = @FCVersionID and @reloadInit = 0)
	begin
		raiserror('Det finns redan en skapad kalkyl på FCVersion %i, med FCProjectID %i',16,10,@FCVersionID, @FCProjectID)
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
		[FCObjectTypeID] = sfcobject.FCObjectTypeID
		,[FCObjectID] = fd.FCObjectID
		,[FCProjectID] = fd.FCProjectID
		,[FCVersionID] = fd.FCVersionID
	from
	 [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl fd
		inner join [INSIKT_METROLIT_SYS].dbo.FCObject sfcobject on
			sfcobject.ID = fd.FCObjectID
	where
		fd.FCProjectID = @FCProjectID
		and fd.FCVersionID = @PrevFCVersionID
		

	if @reloadInit = 1
	begin
		--- här har vi delete

		delete
		from [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl
		where 
			FCProjectID = @FCProjectID
			and FCVersionID = @FCVersionID
			
	end 

		
	
	 create table #InsertedFCObject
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
	into #InsertedFCObject ([FCObjectID], [PrevFCObjectID]);

	select
		[FCObjectID]
		,[PRevFCObjectID]
	into #NewFCObject
	from #InsertedFCObject
	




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


	INSERT INTO [insikt].[FCObject_JusteraProjektKalkyl]
			   ([FCObjectID]
			   ,[FCProjectID]
			   ,[FCVersionID]
			   ,[CreatedByUserID]
			   ,[CreatedDate]
			   ,[ModifiedByUserID]
			   ,[ModifiedDate]
			   ,[IsExternal]
			   ,[IsDeleted]
			   ,[Property_Kapitel]
			   ,[Property_Kalkylpost]
			   ,[Property_Identitet]
			   ,[Property_Sorteringssiffra]
			   ,[Property_ArtikelNr]
			   ,[Property_Benämning]
			   ,[Property_Mängd]
			   ,[Property_Enhet]
			   ,[Property_Material]
			   ,[Property_Grossist]
			   ,[Property_Tid]
			   ,[Property_UE]
			   ,[Property_Rabatt]
			   ,[Property_Spill]
			   ,[Property_Yrke]
			   ,[Property_Konto]
			   ,[Property_PE_Konto]
			   ,[Property_P2_Konto]
			   ,[Property_Vikt]
			   ,[Property_Viktklass]
			   ,[Property_kg_CO2e]
			   ,[Property_CO2klass]
			   ,[Property_Kontomappning]
			   ,[Property_Just_Mängd]
			   ,[Property_Totaltid]
			   ,[Property_Arbetskostnad]
			   ,[Property_Materialkostnad]
			   ,[Property_UE_kostnad]
			   ,[Property_Summa]
			   ,[Property_Aktivitet]
			   ,[Property_Kategori]
			   ,[Property_Skapad]
			   ,[Property_Uppdaterad]
			   ,[Property_Notering])
		select
				[FCObjectID]				= new.[FCObjectID]
			   ,[FCProjectID]				= @FCProjectID
			   ,[FCVersionID]				= @FCVersionID
			   ,[CreatedByUserID]			= f.CreatedByUserID
			   ,[CreatedDate]				= f.CreatedDate
			   ,[ModifiedByUserID]			= f.ModifiedByUserID
			   ,[ModifiedDate]				= f.ModifiedDate
			   ,[IsExternal]				= f.IsExternal
			   ,[IsDeleted]					= f.IsDeleted
			   ,[Property_Kapitel]			= f.Property_Kapitel
			   ,[Property_Kalkylpost]		= f.Property_Kalkylpost
			   ,[Property_Identitet]		= f.Property_Identitet
			   ,[Property_Sorteringssiffra] = f.Property_Sorteringssiffra
			   ,[Property_ArtikelNr]		= f.Property_ArtikelNr
			   ,[Property_Benämning]		= f.Property_Benämning
			   ,[Property_Mängd]			= f.Property_Mängd
			   ,[Property_Enhet]			= f.Property_Enhet
			   ,[Property_Material]			= f.Property_Material
			   ,[Property_Grossist]			= f.Property_Grossist
			   ,[Property_Tid]				= f.Property_Tid
			   ,[Property_UE]				= f.Property_UE
			   ,[Property_Rabatt]			= f.Property_Rabatt
			   ,[Property_Spill]			= f.Property_Spill
			   ,[Property_Yrke]				= f.Property_Yrke
			   ,[Property_Konto]			= f.Property_Konto
			   ,[Property_PE_Konto]			= f.Property_PE_Konto
			   ,[Property_P2_Konto]			= f.Property_P2_Konto
			   ,[Property_Vikt]				= f.Property_Vikt
			   ,[Property_Viktklass]		= f.Property_Viktklass
			   ,[Property_kg_CO2e]			= f.Property_kg_CO2e
			   ,[Property_CO2klass]			= f.Property_CO2klass
			   ,[Property_Kontomappning]	= f.Property_Kontomappning
			   ,[Property_Just_Mängd]		= f.Property_Just_Mängd
			   ,[Property_Totaltid]			= f.Property_Totaltid
			   ,[Property_Arbetskostnad]	= f.Property_Arbetskostnad
			   ,[Property_Materialkostnad]	= f.Property_Materialkostnad
			   ,[Property_UE_kostnad]		= f.Property_UE_kostnad
			   ,[Property_Summa]			= f.Property_Summa
			   ,[Property_Aktivitet]		= f.Property_Aktivitet
			   ,[Property_Kategori]			= f.Property_Kategori
			   ,[Property_Skapad]			= f.Property_Skapad
			   ,[Property_Uppdaterad]		= f.Property_Uppdaterad
			   ,[Property_Notering]			= f.Property_Notering
		--into #FCObject_JusteradProjektKalkyl_fgv
		from
		 [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl f
		inner join #NewFCObject new on
			new.[PrevFCObjectID] = f.FCObjectID
		where
			ISNULL(f.[IsDeleted], 0) = 0

	

	-- exec etl_fact_projekt_budget -> går över till prognos.
	
	  exec ETL_Fact_Projekt_Budget @FCProjectID = @FCProjectID, @FCVersionID = @FCVersionID

	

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
