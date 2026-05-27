


CREATE procedure [insikt].[File_Uploaded_ProjektKalkylfil]
(
	@FileID int
	,@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null	
	
)
as

--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount


begin try
	----------------------------------------------------[import].[Primula_Worktable]----------------------
	-- Start
	--------------------------------------------------------------------------
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'Importera ProjektKalkyl till importtabell från worktable'
			,@Description = ''

	--select * from [INSIKT_METROLIT_SYS].dbo.FileUpload
	-- declare @FileID int = 132

	declare 
        @FCProjectID int = (select FCProjectID from [INSIKT_METROLIT_SYS].dbo.FileUpload where id = @FileID)
    
    declare 
        @Timpris decimal(28,8) = (select timpris from dw.base_FCProject where FCProjectID = @FCProjectID) 
	
	declare 
        @FCVersionID int = (select FCVersionID from insikt.FCProject_Versions where FCProjectID = @FCProjectID)


    if @Timpris is null
	begin
		SELECT -1 as Status, 'Saknar timpris' as Message
		return
	end

    delete from [insikt].[FCObject_JusteraProjektKalkyl] 
    where -- Tar bort tidigare kalkyl för projekt och version innan vi lägger in den nya. Kan bytas ut mot merge i framtiden.
        FCProjectID = @FCProjectID 
        and FCVersionID = @FCVersionID


    drop table if exists #FCObject_JusteradProjektKalkyl;
    create table #FCObject_JusteradProjektKalkyl
    (
        [FCProjectID] int,
        [FCVersionID] int,
        [CreatedByUserID] int,
        [CreatedDate] datetime,
        [Property_Benämning] nvarchar(1000),
        [Property_Mängd] decimal(28,8),
        [Property_Enhet] nvarchar(1000),
        [Property_Material] decimal(28,8),
        [Property_Tid] decimal(28,8),
        [Property_UE] decimal(28,8),
        [Property_Spill] decimal(28,8),
        [Property_Konto] nvarchar(1000),
        [Property_PE_Konto] nvarchar(1000),
        [Property_P2_Konto] nvarchar(1000),
        [Property_Kontomappning] int,
        [Property_Just_Mängd] decimal(28,8),
        [Property_Totaltid] decimal(28,8),
        [Property_Arbetskostnad] decimal(28,8),
        [Property_Materialkostnad] decimal(28,8),
        [Property_UE_kostnad] decimal(28,8),
        [Property_Summa] decimal(28,8),
        [Property_Aktivitet] nvarchar(1000),
        [Property_Kategori] nvarchar(1000),
        [Property_Skapad] datetime,
        [Property_Uppdaterad] datetime,
        [Property_Notering] nvarchar(1000),
        [Property_Konto_Delning] bit
    )


    insert into #FCObject_JusteradProjektKalkyl
    select
        [FCProjectID] = @FCProjectID
        ,[FCVersionID] = @FCVersionID
        ,[CreatedByUserID] = 1
        ,[CreatedDate] = getdate()
        ,[Property_Benämning] = f.Benämning
        ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
        ,[Property_Enhet] = f.Enhet
        ,[Property_Material] = try_cast(f.Material as decimal(28,8))
        ,[Property_Tid] = null -- Ska inte sättas på Matrial
        ,[Property_UE] = null -- Ska inte sättas på Matrial
        ,[Property_Spill] = try_cast(f.Spill as decimal(28,8)) -- Denna kanske inte ska vara med
        ,[Property_Konto] = f.Konto
        ,[Property_PE_Konto] = f.[PE-Konto]
        ,[Property_P2_Konto] = f.[P2-Konto]
        ,[Property_Kontomappning] = NULL
	    ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
        ,[Property_Totaltid] = null -- Ska inte sättas på Matrial
        ,[Property_Arbetskostnad] = NULL -- Ska inte sättas på Matrial
        ,[Property_Materialkostnad] = (cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * try_cast(f.Material as decimal(28,8))
        ,[Property_UE_kostnad] = null -- Ska inte sättas på Matrial
        ,[Property_Summa] = 
                            -- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Tid, 0) * isnull(fcp.Timpris, 0))
							(isnull(f.Mängd, 0) * isnull(f.Spill, 0) * isnull(f.Material, 0)) -- Beräkning för Materialkostnad.
							-- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_UE, 0))
        ,[Property_Aktivitet] = null
        ,[Property_Kategori] = 1 -- Material
        ,[Property_Skapad] = getdate()
        ,[Property_Uppdaterad] = NULL
        ,[Property_Notering] = NULL
        ,[Property_Konto_Delning] = null
	--select *
	from
	    [INSIKT_METROLIT_SA].import.Wikells_Worktable f	
	where
	    f.Material != '0' -- Kategori Material

    union all

    select
		[FCProjectID] = @FCProjectID
        ,[FCVersionID] = @FCVersionID
        ,[CreatedByUserID] = 1
        ,[CreatedDate] = getdate()
        ,[Property_Benämning] = f.Benämning
        ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
        ,[Property_Enhet] = f.Enhet
        ,[Property_Material] = null -- Ska inte sättas på Yrkesarbetare
        ,[Property_Tid] = try_cast(f.Tid as decimal(28,8))
        ,[Property_UE] = null -- Ska inte sättas på Yrkesarbetare
        ,[Property_Spill] = try_cast(f.Spill as decimal(28,8)) -- Denna kanske inte ska vara med
        ,[Property_Konto] = f.Konto
        ,[Property_PE_Konto] = f.[PE-Konto]
        ,[Property_P2_Konto] = f.[P2-Konto]
        ,[Property_Kontomappning] = NULL
	    ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
        ,[Property_Totaltid] = try_cast(f.Tid as decimal(28,8)) * cast(f.Mängd as decimal(28,8))
        ,[Property_Arbetskostnad] = (isnull(f.Mängd, 0) * isnull(f.Tid, 0) * isnull(@Timpris, 0))
        ,[Property_Materialkostnad] = null -- Ska inte sättas på Yrkesarbetare
        ,[Property_UE_kostnad] = null -- Ska inte sättas på Yrkesarbetare
        ,[Property_Summa] = 
                            (isnull(f.Mängd, 0) * isnull(f.Tid, 0) * isnull(@Timpris, 0))
							-- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Spill, 0) * isnull(justProjKalkyl.Property_Material, 0)) -- Beräkning för Materialkostnad.
							-- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_UE, 0))
        ,[Property_Aktivitet] = null
        ,[Property_Kategori] = 5 -- Yrkesarbetare
        ,[Property_Skapad] = getdate()
        ,[Property_Uppdaterad] = NULL
        ,[Property_Notering] = NULL
        ,[Property_Konto_Delning] = null
	-- select *
	from
	    [INSIKT_METROLIT_SA].import.Wikells_Worktable f
	where 
		f.Tid != '0' -- Kategori Yrkesarbetare

    union all

    select
		[FCProjectID] = @FCProjectID
        ,[FCVersionID] = @FCVersionID
        ,[CreatedByUserID] = 1
        ,[CreatedDate] = getdate()
        ,[Property_Benämning] = f.Benämning
        ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
        ,[Property_Enhet] = f.Enhet
        ,[Property_Material] = null -- Ska inte sättas på UE
        ,[Property_Tid] = null -- Ska inte sättas på UE
        ,[Property_UE] = f.UE
        ,[Property_Spill] = try_cast(f.Spill as decimal(28,8)) -- Denna kanske inte ska vara med
        ,[Property_Konto] = f.Konto
        ,[Property_PE_Konto] = f.[PE-Konto]
        ,[Property_P2_Konto] = f.[P2-Konto]
        ,[Property_Kontomappning] = NULL
	    ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
        ,[Property_Totaltid] = null -- Ska inte sättas på UE
        ,[Property_Arbetskostnad] = null -- Ska inte sättas på UE
        ,[Property_Materialkostnad] = null -- Ska inte sättas på UE
        ,[Property_UE_kostnad] = (isnull(f.UE, 0) * cast(f.Mängd as decimal(28,8)))
        ,[Property_Summa] = 
                            -- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Tid, 0) * isnull(fcp.Timpris, 0))
							-- (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Spill, 0) * isnull(justProjKalkyl.Property_Material, 0)) -- Beräkning för Materialkostnad.
							(isnull(f.Mängd, 0) * isnull(f.UE, 0))
        ,[Property_Aktivitet] = null
        ,[Property_Kategori] = 4 -- UE
        ,[Property_Skapad] = getdate()
        ,[Property_Uppdaterad] = null
        ,[Property_Notering] = null
        ,[Property_Konto_Delning] = null
	-- select *
	from
	    [INSIKT_METROLIT_SA].import.Wikells_Worktable f
	where 
		f.UE != '0' -- Kategori UE

    -- select * from #FCObject_JusteradProjektKalkyl

    exec [app].[SyncTable]
        @SourceTable = '#FCObject_JusteradProjektKalkyl' -- Källtabell
        ,@TargetTable = '[insikt].[FCObject_JusteraProjektKalkyl]' -- Måltabell
        ,@JoinColumns = 'FCProjectID, FCVersionID' -- Kolumner i joinvillkor mellan käll- och måltabell.
        ,@DeleteMode = 3 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted, 3 = Borttagna lämnas kvar (endast insert/update)
        ,@TargetFilter = '
                        exists
                        (
                            select 
                                1 
                            from 
                                #FCObject_JusteradProjektKalkyl sync_src 
                            where 
                                sync_src.FCProjectID = [insikt].[FCObject_JusteraProjektKalkyl].FCProjectID
                                and sync_src.FCVersionID = [insikt].[FCObject_JusteraProjektKalkyl].FCVersionID
                        )' 
        ,@SupressWarnings = 0 -- Ge ej varningar.
        ,@Debug = 0 -- Debugläge på eller av. Vid @Debug = 1 så skrivs synkroniserings-sqlen ut istället för att exekveras.
		
    -- select * from [insikt].[FCObject_JusteraProjektKalkyl]


	-- Kör etl_fact_projekt_budget med fcprojectid och fcversionid
	exec [dbo].[ETL_Fact_Projekt_Budget] 
        @FCProjectID = @FCProjectID
        ,@FCVersionID = @FCVersionID


		
	select 1 as Status, 'OK' as Message	
					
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

