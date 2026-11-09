SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








--exec  [insikt].[File_Uploaded_Primulafil] @FileID = 3
 CREATE procedure [insikt].[File_Uploaded_ProjektKalkylfil_old]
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
	--declare @FileID int = 34
	declare @FCProjectID int = NULL
	set @FCProjectID = (select FCProjectID from [INSIKT_METROLIT_SYS].dbo.FileUpload where id = @FileID)



	declare @Timpris decimal(28,8)
	select @Timpris = (select timpris from dw.base_FCProject where FCProjectID = @FCProjectID) 
	

	if @Timpris is null
	begin
		SELECT -1 as Status, 'Saknar timpris' as Message
		return
		--raiserror('Det finns inget timpris för FCProjectID %i',16,10,@FCProjectID)
	end




	--set @FCProjectID = 1
	--select * from [INSIKT_METROLIT_SYS].dbo.FileUpload
	--select * from [INSIKT_METROLIT_SYS].dbo.FCProject
	--select * from [INSIKT_METROLIT_SYS].dbo.FCVersion
	--select * from [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStep
	--select * from [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess

	--Identifiera vilket version som är öppen för att ersätta kalkylen i akutell version
	--declare @CurrentFCVersionID int 
	--select 
	--	@CurrentFCVersionID = FCVersionID
	--from 
	-- [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess
	--where
	--	FCProjectID = @FCProjectID
	--	and CurrentStepID is not null
	--drop table if exists insikt.xxxx_FCProjectParam
	--select
	--	FCProjectID = @FCProjectID
	--into 
	--	insikt.xxxx_FCProjectParam

	--select * from insikt.xxxx_FCProjectParam
	--select * from [INSIKT_METROLIT_SYS].dbo.FileUpload
		--select * from [INSIKT_METROLIT_SYS].dbo.fcproject
	--declare @FCProjectID int = 1, @FileID int = 1

	declare @FCVersionID int 

	select 
	@FCVersionID = FCversionID
	-- select * 
	from insikt.FCProject_Versions
	where FCProjectID = @FCProjectID


	--delete f
	----select *
	--from
	--	[dw].[fact_JusteraProjektKalkyler] f
	--where
	--	f.FCProjectID = @FCProjectID
		
		
	
		
		--declare @CurrentFCVersionID int = 1000, @FCProjectID int = 1
		drop table if exists #FCObjectAttErsätta
		select distinct
			FCObjectID
		into #FCObjectAttErsätta
		from
			insikt.FCObject_JusteraProjektKalkyl
		where
			FCProjectID = @FCProjectID
			and FCVersionID = @FCVersionID
		
		--select * from #FCObjectAttErsätta
		delete f
		--select *
		from
			[insikt].[FCObject_JusteraProjektKalkyl] f
		where
			FCProjectID = @FCProjectID
			and FCVersionID = @FCVersionID 
				--inner join #FCObjectAttErsätta fco on
				--	fco.FCObjectID = f.FCObjectID

		delete f
		--select f.*
		from
		 [INSIKT_METROLIT_SYS].dbo.FCObject f
				inner join #FCObjectAttErsätta fco on
					fco.FCObjectID = f.ID

		--Timpriset ska uppdateras antingen via planeringstyp eller från dataimport men har här satts till 450 kr för att få in beräknade siffror enligt excelfil
		--declare @FCProjectID int = 1
		
		--select * from [insikt].[FCObject_Wikells]
		--declare @FCProjectID int = 1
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
		--declare @FCProjectID int = 9, 
		--declare @Timpris int = 450
		
		select
			[FCObjectID] = NULL
           ,[FCProjectID] = @FCProjectID
		   ,[FCVersionID] = @FCVersionID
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
           ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
           ,[Property_Enhet] = f.Enhet
           ,[Property_Material] = try_cast(f.Material as decimal(28,8))
           ,[Property_Grossist] = f.Grossist
           ,[Property_Tid] = try_cast(f.Tid as decimal(28,8))
           ,[Property_UE] = try_cast(f.UE as decimal(28,8))
           ,[Property_Rabatt] = f.Rabatt
           ,[Property_Spill] = try_cast(f.Spill as decimal(28,8))
           ,[Property_Yrke] = f.Yrke
           ,[Property_Konto] = f.Konto
           ,[Property_PE_Konto] = f.[PE-Konto]
           ,[Property_P2_Konto] = f.[P2-Konto]
           ,[Property_Vikt] = cast(f.Vikt as decimal(28,8))
           ,[Property_Viktklass] = f.Viktklass 
           ,[Property_kg_CO2e] = cast(f.[kg CO2e] as decimal(28,8))
           ,[Property_CO2klass] = f.CO2klass
           ,[Property_Kontomappning] = NULL
		   ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
           ,[Property_Totaltid] = cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8))
           ,[Property_Arbetskostnad] = NULL -- Om det är materialkostnad vill vi inte se kostander för det som faller inom Arbete. /OM
           ,[Property_Materialkostnad] = (cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * try_cast(f.Material as decimal(28,8))
           ,[Property_UE_kostnad] = cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8))
           ,[Property_Summa] = 
									--((cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8)) ) * @Timpris) --Arbetskostnad
									--+ 
									(cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * try_cast(f.Material as decimal(28,8)) --Materialkostnad
									+
									cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8)) --UE - Kostnad
           ,[Property_Aktivitet] = NULL
           ,[Property_Kategori] = 1 --Material
           ,[Property_Skapad] = getdate()
           ,[Property_Uppdaterad] = NULL
           ,[Property_Notering] = NULL
		--select *
		from
		 [INSIKT_METROLIT_SA].import.Wikells_Worktable f	
		where
			f.Material <> '0'
			
		-- 	union all
	
		-- select
		-- 	[FCObjectID] = NULL
        --    ,[FCProjectID] = @FCProjectID
		--    ,[FCVersionID] = @FCVersionID
        --    ,[CreatedByUserID] = 1
        --    ,[CreatedDate] = getdate()
        --    ,[ModifiedByUserID] = NULL
        --    ,[ModifiedDate] = NULL
        --    ,[IsExternal] = NULL
        --    ,[IsDeleted] = NULL
        --    ,[Property_Kapitel] = f.Kapitel
        --    ,[Property_Kalkylpost] = f.Kalkylpost
        --    ,[Property_Identitet] = f.Identitet
        --    ,[Property_Sorteringssiffra] = f.Sorteringssiffra
        --    ,[Property_ArtikelNr] = f.ArtikelNr
        --    ,[Property_Benämning] = f.Benämning
        --    ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
        --    ,[Property_Enhet] = f.Enhet
        --    ,[Property_Material] = try_cast(f.Material as decimal(28,8))
        --    ,[Property_Grossist] = f.Grossist
        --    ,[Property_Tid] = cast(f.Tid as decimal(28,8))
        --    ,[Property_UE] = cast(f.UE as decimal(28,8))
        --    ,[Property_Rabatt] = f.Rabatt 
        --    ,[Property_Spill] = cast(f.Spill as decimal(28,8))
        --    ,[Property_Yrke] = f.Yrke
        --    ,[Property_Konto] = f.Konto
        --    ,[Property_PE_Konto] = f.[PE-Konto]
        --    ,[Property_P2_Konto] = f.[P2-Konto]
        --    ,[Property_Vikt] = cast(f.Vikt as decimal(28,8))
        --    ,[Property_Viktklass] = f.Viktklass 
        --    ,[Property_kg_CO2e] = cast(f.[kg CO2e] as decimal(28,8))
        --    ,[Property_CO2klass] = f.CO2klass
        --    ,[Property_Kontomappning] = NULL
		--    ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
        --    ,[Property_Totaltid] = cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8))
        --    ,[Property_Arbetskostnad] = (cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8)) ) * @Timpris --* fcp.Timpris
        --    ,[Property_Materialkostnad] = NULL -- Om det är Arbetskostnad vill vi inte se kostnader för Material
        --    ,[Property_UE_kostnad] = cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8))
        --    ,[Property_Summa] = 
		-- 							((cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8)) ) * @Timpris) --* fcp.Timpris --Arbetskostnad
		-- 							--+ 
		-- 							--(cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * try_cast(f.Material as decimal(28,8)) --Materialkostnad
		-- 							+
		-- 							cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8)) --UE - Kostnad
        --    ,[Property_Aktivitet] = NULL
        --    ,[Property_Kategori] = 5 --Arbete
        --    ,[Property_Skapad] = getdate()
        --    ,[Property_Uppdaterad] = NULL
        --    ,[Property_Notering] = NULL
		-- --select *
		-- from
		--  [INSIKT_METROLIT_SA].import.Wikells_Worktable f	
		-- 	--inner join dw.base_FCProject fcp on
		-- 	--	fcp.FCProjectID = @FCProjectID
		-- where 
		-- 	f.Material <> '0'
		-- 	and f.Tid > 0.00001

			union all
	
		select
			[FCObjectID] = NULL
           ,[FCProjectID] = @FCProjectID
		   ,[FCVersionID] = @FCVersionID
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
           ,[Property_Mängd] = cast(f.mängd as decimal(28,8))
           ,[Property_Enhet] = f.Enhet
           ,[Property_Material] = try_cast(f.Material as decimal(28,8))
           ,[Property_Grossist] = f.Grossist
           ,[Property_Tid] = cast(f.Tid as decimal(28,8))
           ,[Property_UE] = cast(f.UE as decimal(28,8))
           ,[Property_Rabatt] = f.Rabatt 
           ,[Property_Spill] = cast(f.Spill as decimal(28,8))
           ,[Property_Yrke] = f.Yrke
           ,[Property_Konto] = f.Konto
           ,[Property_PE_Konto] = f.[PE-Konto]
           ,[Property_P2_Konto] = f.[P2-Konto]
           ,[Property_Vikt] = cast(f.Vikt as decimal(28,8))
           ,[Property_Viktklass] = f.Viktklass 
           ,[Property_kg_CO2e] = cast(f.[kg CO2e] as decimal(28,8))
           ,[Property_CO2klass] = f.CO2klass
           ,[Property_Kontomappning] = NULL
		   ,[Property_Just_Mängd] = cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))
           ,[Property_Totaltid] = cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8))
           ,[Property_Arbetskostnad] = (cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8)) ) * @Timpris --* fcp.Timpris
           ,[Property_Materialkostnad] = NULL -- Om det är Arbetskostnad vill vi inte se kostnader för Material
           ,[Property_UE_kostnad] = cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8))
           ,[Property_Summa] = 
									((cast(f.Mängd as decimal(28,8)) * cast(f.Tid as decimal(28,8)) ) * @Timpris) --* fcp.Timpris --Arbetskostnad
									--+ 
									--(cast(f.Mängd as decimal(28,8)) * cast(f.Spill as decimal(28,8))) * try_cast(f.Material as decimal(28,8)) --Materialkostnad
									+
									cast(f.mängd as decimal(28,8)) * cast(f.UE as decimal(28,8)) --UE - Kostnad
           ,[Property_Aktivitet] = NULL
           ,[Property_Kategori] = 5 --Arbete
           ,[Property_Skapad] = getdate()
           ,[Property_Uppdaterad] = NULL
           ,[Property_Notering] = NULL
		--select *
		from
		 [INSIKT_METROLIT_SA].import.Wikells_Worktable f	
			--inner join dw.base_FCProject fcp on
			--	fcp.FCProjectID = @FCProjectID
		where 
			f.Material = '0'
			
			

	--select * from [dw].[fact_JusteraProjektKalkyler]
		--select * from [dw].[fact_Wikells_ProjektKalkyler]
		--declare @FCProjectID int = 1, @FileID int = 34
	INSERT INTO [dw].[fact_JusteraProjektKalkyler]
           ([FileID]
		   ,[FCProjectID]
           ,[Kapitel]
           ,[Kalkylpost]
           ,[Identitet]
           ,[Sorteringssiffra]
           ,[ArtikelNr]
           ,[Benämning]
           ,[Mängd]
           ,[Enhet]
           ,[Material]
           ,[Grossist]
           ,[Tid]
           ,[UE]
           ,[Rabatt]
           ,[Spill]
           ,[Yrke]
           ,[Konto]
           ,[PE-Konto]
           ,[P2-Konto]
           ,[Vikt]
           ,[Viktklass]
           ,[kg CO2e]
           ,[CO2klass]
		   ,[KopplatKontoID]
		   ,[IncUpdate]
		   ,[FCObjectRadID]
		   ,[Summa])
		--declare @FCProjectID int = 9, @FileID int = 37
		select
			[FileID] = @FileID
			,[FCProjectID] = @FCProjectID
			,[Kapitel] = f.Property_Kapitel
			,[Kalkylpost] = f.Property_Kalkylpost
			,[Identitet] = f.Property_Identitet
			,[Sorteringssiffra] = f.Property_Sorteringssiffra
			,[ArtikelNr] = f.Property_ArtikelNr
			,[Benämning] = f.Property_Benämning
			,[Mängd]  = cast(f.Property_Mängd as decimal(28,8))
			,[Enhet] = f.Property_Enhet
			,[Material] = try_cast(f.Property_Material as decimal(28,8))
			,[Grossist] = f.Property_Grossist
			,[Tid] = cast(f.Property_Tid as decimal(28,8))
			,[UE] = cast(f.Property_UE as decimal(28,8))
			,[Rabatt] = cast(f.Property_Rabatt as decimal(28,8))
			,[Spill] = cast(f.Property_Spill as decimal(28,8))
			,[Yrke] = f.Property_Yrke
			,[Konto] = f.Property_Konto
			,[PE-Konto] = f.Property_PE_Konto
			,[P2-Konto] = f.Property_P2_Konto
			,[Vikt] = cast(f.Property_Vikt as decimal(28,8))
			,[Viktklass] = f.Property_Viktklass
			,[kg CO2e]  = cast(f.Property_kg_CO2e as decimal(28,8))
			,[CO2klass] = f.Property_CO2klass
			--Här vill vi på nåt sätt kanske hitta grundmappning istället för att alltid behöva mappa alla rader vilket inte känns realistiskt.
			--Kontokopplingen bör ju vara samma för alla projekt. Alltså att konto 4050 i Wikells alltid styr mot samma konto i INSIKT, eller...?
			--Skapa FCObjekt där kund underhåller grundmappningen som vi utgår från sen kan dom göra justeringar per projekt om en mappning inte stämmer eller saknas?
			,[KopplatKontoID] = -1 
			,[IncUpdate] = 1
			,[FCObjectRadID] = f.ID
			,[Summa] = f.Property_Summa
		--select *
		from
			[insikt].[FCObject_JusteraProjektKalkyl] f
		where
			f.FCProjectID = @FCProjectID

		


		-- Kör etl_fact_projekt_budget med fcprojectid och fcversionid

		exec [dbo].[ETL_Fact_Projekt_Budget] @FCProjectID = @FCProjectID, @FCVersionID = @FCVersionID


		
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
