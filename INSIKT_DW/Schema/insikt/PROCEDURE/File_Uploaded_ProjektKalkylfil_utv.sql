
 

--exec  [insikt].[File_Uploaded_Primulafil] @FileID = 3
 CREATE procedure [insikt].[File_Uploaded_ProjektKalkylfil_utv]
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

	
	declare @FCProjectID int = NULL
	--declare @FileID int = 37
	set @FCProjectID = (select FCProjectID from INSIKT_METROLIT_SYS.dbo.FileUpload where id = @FileID)
	

	declare @FCVersionID int
	declare @FCVersionStatus nvarchar(max)
	declare @StatusMessage nvarchar(max) = 'Ok'
	declare @Status int  = 1
	declare @Targetfilter nvarchar(max)

	--Timpriset ska uppdateras antingen via planeringstyp eller från dataimport men har här satts till 450 kr för att få in beräknade siffror enligt excelfil
	declare @TimprisExempel decimal(28,8) = 450


	if not exists (select 1 from insikt.FCProject_Versions v where v.FCProjectID = @FCProjectID and v.ProcessIsWriteEnabled = 1)
	begin
	
		set @StatusMessage = 'Filen går inte att ladda upp. Det saknas en öppen kalkylversion för projektet'
		set @Status = -1

	end




	if @Status = 1
	begin
		
		select @TargetFilter = concat_ws(' and ',
		'FCProjectID = ' + cast(@FCProjectID as nvarchar(max)),
		'FCVersionID = ' + cast(FCVersionID as nvarchar(max))
		) from insikt.FCProject_Versions where FCProjectID = @FCProjectID

		select
			[FCObjectID] = NULL
           ,[FCProjectID] = @FCProjectID
		   ,[FCVersionID] = v.FCVersionID
           ,[CreatedByUserID] = 1
           ,[CreatedDate] = getdate()
           ,[ModifiedByUserID] = NULL
           ,[ModifiedDate] = NULL
           ,[IsExternal] = NULL
           ,[IsDeleted] = NULL
           ,[Property_Kapitel] = f.Kapitel
           ,[Property_Kalkylpost] = f.Kalkylpost
           ,[Property_Identitet] = f.Identitet
           ,[Property_Sorteringssiffra] = f.Sorteringssiffra
           ,[Property_ArtikelNr] = f.ArtikelNr
           ,[Property_Benämning] = f.Benämning
           ,[Property_Mängd] = f.Mängd
           ,[Property_Enhet] = f.Enhet
           ,[Property_Material] = f.Material
           ,[Property_Grossist] = f.Grossist
           ,[Property_Tid] = f.Tid
           ,[Property_UE] = f.UE
           ,[Property_Rabatt] = f.Rabatt
           ,[Property_Spill] = f.Spill
           ,[Property_Yrke] = f.Yrke
           ,[Property_Konto] = f.Konto
           ,[Property_PE_Konto] = f.[PE-Konto]
           ,[Property_P2_Konto] = f.[P2-Konto]
           ,[Property_Vikt] = f.Vikt
           ,[Property_Viktklass] = f.Viktklass 
           ,[Property_kg_CO2e] = f.[kg CO2e]
           ,[Property_CO2klass] = f.CO2klass
           ,[Property_Kontomappning] = NULL
		   ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
           ,[Property_Totaltid] = cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8))
           ,[Property_Arbetskostnad] = cast(f.tid as decimal(28,8)) * @TimprisExempel
           ,[Property_Materialkostnad] = (cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * cast(f.Material as decimal(28,8))
           ,[Property_UE_kostnad] = cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8))
           ,[Property_Summa] = 
									(cast(f.mängd as decimal(28,8)) * cast(f.tid as decimal(28,8))) * @TimprisExempel --Arbetskostnad
									+ 
									(cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * cast(f.Material as decimal(28,8)) --Materialkostnad
									+
									cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8)) --UE - Kostnad
           ,[Property_Aktivitet] = NULL
           ,[Property_Kategori] = NULL
           ,[Property_Skapad] = getdate()
           ,[Property_Uppdaterad] = NULL
           ,[Property_Notering] = NULL
			into #FCObject_JusteraProjektKalkyl 
			-- select * 
		from
			INSIKT_METROLIT_SA.import.Wikells_Worktable f
			inner join insikt.FCProject_Versions v on
					v.FCProjectID = @FCProjectID



		-- in med sync här mot fcobject tabellen (dw)
		
		exec app.SyncTable
			@SourceTable  = '#FCObject_JusteraProjektKalkyl'
			,@JoinColumns = 'FCProjectID, FCVersionID'-- 
			,@TargetTable = '[insikt].[FCObject_JusteraProjektKalkyl_test_utv]'
			,@TargetFilter = @TargetFilter
			,@DeleteMode  = 2 -- IsDeleted
		
		

	end

		Select
			Status = @Status
			,Message = @StatusMessage
					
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
