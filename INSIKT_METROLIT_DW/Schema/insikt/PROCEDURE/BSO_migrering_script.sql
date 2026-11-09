SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE proc [insikt].[BSO_migrering_script] as


-----------------------------### PREP #### --------------------------------------------------------------

drop table if exists #SA_BSO

--create table #SA_BSO (
--    Projektnummer INT, -- gör den här till nvarchar(max) istället så slipper vi casten i joinen sen.
--    Kontonummer INT NULL,
--    Produktionsbudget DECIMAL(28,8),
--    ÄTA DECIMAL(28,8),
--    Inköp DECIMAL(28,8),
--	BÅK DECIMAL(28,8)
--);
--
--insert into #SA_BSO (Projektnummer, Kontonummer, Produktionsbudget, ÄTA, Inköp,BÅK)
--VALUES
--(130120, NULL,		  0,	  3088824, 0,0),
--(130120, 4010,  1365089,            0, 0,0),
--(130120, 4020,  4240000,       207636, 0,0),
--(130120, 4110,   592235,             0,0,0),
--(130120, 4171,   108000,             0,0,0),
--(130120, 4270,    44850,             0,0,0),
--(130120, 4310,    58800,             0,0,0),
--(130120, 4320,  8111294,      2893213, 0,0),
--(130120, 4332,  1758600,             0,0,0),
--(130120, 4334,  1674500,       293331, 0,0);


drop table if exists #DW_BSO
select
	FCProjectID = fcp.FCProjectID
	,FCVersionID = fcv.FCVersionID
	,ProjectCode = fcp.Code
	,KontoID    = isnull(k.KontoID,-1)
	,ProjektBudget = src.Produktionsbudget
	,ÄTA = src.ÄTA
	,Inköp = src.Inköp
	,BÅK = src.BÅK
into #DW_BSO
-- select *
from
 [INSIKT_METROLIT_SA].import.migrering_bso src
	inner join dw.base_FCProject fcp on
		fcp.Code = cast(src.Projektnummer as nvarchar(max))
	left join dw.base_Konto k on 
		k.Code = src.Kontonummer
	left join insikt.FCProject_Versions fcv on
		fcv.FCProjectID = fcp.FCProjectID



-------------------------------------##### BUDGET ##### -----------------------------------------------------

drop table if exists #budget_insert


select
	FCProjectID
	,FCVersionID
	,KontoID
	,ProjektBudget = sum(Projektbudget)
	,FCObjectTypeID = 6
into #budget_insert 
from
	#DW_BSO
group by FCProjectID, FCVersionID,KontoID
having sum(Projektbudget) <> 0 



--select * from #budget_insert


create table #budget_insert_return (FCObjectID int,FCProjectID int, FCVersionID int, KontoID int)


merge into [INSIKT_METROLIT_SYS].[dbo].[FCObject] as target
using #budget_insert as source
on 1 = 0
when not matched then 
	insert ([FCObjectTypeID], [Name])
	values ([FCObjectTypeID], '-- FCObject stored in DW --')
output
	inserted.[ID] as FCObjectID 
	,source.[FCProjectID] as FCProjectID
	,source.[FCVersionID] as FCVersionID
	,source.[KontoID] as KontoID
into #budget_insert_return ([FCObjectID], [FCProjectID],[FCVersionID],[KontoID]);









INSERT INTO [insikt].[FCObject_JusteraProjektKalkyl]
           ([FCObjectID]
           ,[FCProjectID]
           ,[FCVersionID]
		   ,[CreatedByUserID]
		   ,[CreatedDate]
		   ,[Property_Kontomappning]
           ,[Property_Summa])
		   select
			[FCObjectID] = bir.FCObjectID
           ,[FCProjectID] = bi.FCProjectID
           ,[FCVersionID] = bi.FCVersionID
		   ,[CreatedByUserID] = -1
		   ,[CreatedDate] = GETUTCDATE()
		   ,[Property_Kontomappning] = bi.KontoID
           ,[Property_Summa]    = bi.ProjektBudget
from
	#budget_insert bi
	inner join #budget_insert_return bir on
		bir.FCProjectID = bi.FCProjectID
		and bir.FCVersionID = bi.FCVersionID
		and bir.KontoID = bi.KontoID

	


	-- Den här drar igång nu så att vi flyttar över till prognos och inköp kommer skapas automatiskt (endast huvudet)

	insert into [dbo].[FCProject_TriggerIncUpdateEvent]
			(
				FCProjectID
				,FCVersionID
				,ProcessAdd_Budget
			)
			select distinct
				FCProjectID
				,FCVersionID
				,ProcessAdd_Budget = 1
			from
				#budget_insert




---------------------------------------------##### KALKYL (BÅK) ###### ----------------------------------


		-- 	select
		-- 		FCProjectID
		-- 		,FCVersionID
		-- 		,KontoID
		-- 		,BÅK = sum(BÅK)
		-- 	into #Kalkyl_insert
		-- 	from
		-- 		#DW_BSO
		-- 	group by 
		-- 		FCProjectID
		-- 		,FCVersionID
		-- 		,KontoID
		-- 	having sum(BÅK) <> 0


		-- INSERT INTO [dw].[fact_Projekt_Planning]
		-- 			([FCProjectID]
		-- 			,[FCVersionID]
		-- 			,[KontoID]
		-- 			,[Kalkyl]
		-- 			,[Klar]
		-- 			,[AuditUser]
		-- 			,[AuditTime]
		-- 			,[ExistsInWriteTable]
		-- 			,[IncUpdate]
		-- 			,[RowTypeID])
		-- select
		-- 	[FCProjectID] = f.FCProjectID
        --    ,[FCVersionID] = f.FCVersionID
        --    ,[KontoID] = f.KontoID
        --    ,[Kalkyl] = f.BÅK
        --    ,[Klar] = 0
        --    ,[AuditUser] = 'Migrering BSO'
        --    ,[AuditTime] = GETUTCDATE()
        --    ,[ExistsInWriteTable] = 0
        --    ,[IncUpdate] = 1
        --    ,[RowTypeID] = 210 -- enligt hur triggern insertar
		-- from
		-- 	#Kalkyl_insert f





			







--------------------------------------------------------###### ÄTA ##### -----------------------------------------


-- Notering: ÄTA ska vara innan inköp. Ska markeras som "i prognos". Trigga den delen.

-- ÄTA huvudet ska heta "Ingående balans BSO" Äta nr E1.
drop table if exists #Total_ÄTA
drop table if exists #ÄTA_rader


select
	FCProjectID
	,FCVersionID
	,TotalÄTA = sum(ÄTA)
	,FCObjectTypeID = 2
into #Total_ÄTA
from
	#DW_BSO
where KontoID <> -1
group by 
	FCProjectID 
	,FCVersionID


select
	FCProjectID
	,FCVersionID
	,KontoID
	,ÄTA = sum(ÄTA)
	,FCObjectTypeID = 3
into #ÄTA_rader
from
	#DW_BSO
where KontoID <> -1
group by
	FCProjectID
	,FCVersionID
	,KontoID
having sum(ÄTA) <> 0




create table #ÄTA_total_insert_return (FCObjectID int,FCProjectID int, FCVersionID int)


merge into [INSIKT_METROLIT_SYS].[dbo].[FCObject] as target
using #Total_ÄTA as source
on 1 = 0
when not matched then 
	insert ([FCObjectTypeID], [Name])
	values ([FCObjectTypeID], '-- FCObject stored in DW --')
output
	inserted.[ID] as FCObjectID 
	,source.[FCProjectID] as FCProjectID
	,source.[FCVersionID] as FCVersionID
into #ÄTA_total_insert_return ([FCObjectID], [FCProjectID],[FCVersionID]);




INSERT INTO [insikt].[FCObject_ÄTA]
           ([FCObjectID]
           ,[FCProjectID]
           ,[FCVersionID]
           ,[CreatedByUserID]
           ,[CreatedDate]
		   ,[IsReadOnly]
           ,[Property_Nr]
           ,[Property_Namn]
           ,[Property_Sortering]
		   ,[Property_Avtalat]
		   ,[Property_Skrivskyddad]
		   ,[Property_Ekonomistatus]
		   ,[Property_I_prognos])
	select
			[FCObjectID] = ätaReturn.FCObjectID
           ,[FCProjectID] = ätaReturn.FCProjectID
           ,[FCVersionID] = ätaReturn.FCVersionID
           ,[CreatedByUserID] = -1
           ,[CreatedDate] = getutcdate()
		   ,[IsReadOnly] = 1
           ,[Property_Nr] = 'E1'
           ,[Property_Namn] = 'Ingående balans BSO'
           ,[Property_Sortering] = 1
		   ,[Property_Avtalat] = äta.TotalÄTA
		   ,[Property_Skrivskyddad] = 1
		   ,[Property_Ekonomistatus] = 7
		   ,[Property_I_prognos] = 1 
		   -- Avtalad kostnad.
	from
		#Total_ÄTA äta
		inner join #ÄTA_total_insert_return ätaReturn on
			ätaReturn.FCProjectID = äta.FCProjectID
			and ätaReturn.FCVersionID = äta.FCVersionID

			


create table #ÄTA_rader_insert_return (FCObjectID int,FCProjectID int, FCVersionID int,KontoID int)


merge into [INSIKT_METROLIT_SYS].[dbo].[FCObject] as target
using #ÄTA_rader as source
on 1 = 0
when not matched then 
	insert ([FCObjectTypeID], [Name])
	values ([FCObjectTypeID], '-- FCObject stored in DW --')
output
	inserted.[ID] as FCObjectID 
	,source.[FCProjectID] as FCProjectID
	,source.[FCVersionID] as FCVersionID
	,source.[KontoID] as KontoID
into #ÄTA_rader_insert_return ([FCObjectID], [FCProjectID],[FCVersionID],[KontoID]);






INSERT INTO [insikt].[FCObject_ÄTA_rader]
           ([FCObjectID]
           ,[FCProjectID]
           ,[FCVersionID]
           ,[CreatedByUserID]
           ,[CreatedDate]
           ,[Property_Nr]
           ,[Property_ÄTA]
           ,[Property_Namn]
           ,[Property_Konto]
           ,[Property_Enhet]
           ,[Property_Antal]
           ,[Property_Enhetspris])
     select
			[FCObjectID] = ätaRadReturn.FCObjectID
           ,[FCProjectID] = ätaRadReturn.FCProjectID
           ,[FCVersionID] = ätaRadReturn.FCVersionID
           ,[CreatedByUserID] = -1
           ,[CreatedDate] = GETUTCDATE()
           ,[Property_Nr] = null
           ,[Property_ÄTA] =ätaHuvud.ID
           ,[Property_Namn] = 'Ingående balans BSO'
           ,[Property_Konto] = ätaRad.KontoID
           ,[Property_Enhet] = 3
           ,[Property_Antal] = 1
           ,[Property_Enhetspris] = ätaRad.ÄTA
		   -- select *
from
	insikt.FCObject_ÄTA ätaHuvud
	inner join #ÄTA_total_insert_return ätaHuvudReturn on
		ätaHuvudReturn.FCObjectID = ätaHuvud.FCObjectID
		and ätaHuvudReturn.FCProjectID =ätaHuvud.FCProjectID
		and ätaHuvudReturn.FCVersionID = ätaHuvud.FCVersionID
	inner join #ÄTA_rader_insert_return ätaRadReturn on
		ätaRadReturn.FCProjectID = ätaHuvud.FCProjectID
		and ätaRadReturn.FCVersionID = ätaHuvud.FCVersionID
	inner join #ÄTA_rader ätaRad on
		ätaRad.FCProjectID = ätaRadReturn.FCProjectID
		and ätaRad.FCVersionID =ätaRadReturn.FCVersionID
		and ätaRad.KontoID = ätaRadReturn.KontoID



	-- Bättre att bara köra en full istället..
	-- Sen i trigger så kör vi från ätaReturn istället.


	
	select 
		äta.ID
		,FCProjectID = äta.FCProjectID
		,FCVersionID = äta.FCVersionID
	into #FCObject_ÄTA_trigger
	from
		insikt.FCObject_ÄTA äta
		inner join #ÄTA_total_insert_return ätaReturn on
			ätaReturn.FCProjectID = äta.FCProjectID
			and ätaReturn.FCVersionID = äta.FCVersionID


		exec [dbo].[ETL_FCObject_ÄTA-rader]
	

		exec [dbo].[ETL_FCObject_ÄTA]
			




	insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,FCVersionID,ProcessAdd_ÄTA)
			select 
				FCProjectID = FCProjectID
				,FCVersionID = FCVersionID
				,ProcessAdd_ÄTA = 1
			from
				#FCObject_ÄTA_trigger
	



---------------------------------- ##### INKÖP ####--------------------------------------------------------------------

-- körs sep i insikt.BSO_migrering_Script_inköp

GO
