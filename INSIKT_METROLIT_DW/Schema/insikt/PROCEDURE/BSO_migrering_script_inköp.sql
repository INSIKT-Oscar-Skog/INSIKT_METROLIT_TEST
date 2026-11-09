SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE proc [insikt].[BSO_migrering_script_inköp] as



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
from
 [INSIKT_METROLIT_SA].import.migrering_bso src
	inner join dw.base_FCProject fcp on
		fcp.Code = cast(src.Projektnummer as nvarchar(max))
	left join dw.base_Konto k on 
		k.Code = src.Kontonummer
	left join insikt.FCProject_Versions fcv on
		fcv.FCProjectID = fcp.FCProjectID



select
	FCProjectID
	,FCVersionID
	,KontoID
	,avserBelopp = sum(ProjektBudget)
into #avserBelopp
from
	#DW_BSO dWsrc
group by FCProjectID,FCVersionID,KontoID
having sum(Inköp) <> 0



select
	FCProjectID
	,FCVersionID
	,KontoID
	,Inköp = sum(Inköp)
into #inköp_insert
from
	#DW_BSO dWsrc
group by FCProjectID,FCVersionID,KontoID
having sum(Inköp) <> 0



drop table if exists #inköp_insert_final
select
	FCProjectID = inköpIns.FCProjectID
	,FCVersionID = inköpIns.FCVersionID
	,KontoID = inköpIns.KontoID
	,Inköp_Parent_ID = fcInköp.ID
	,Property_InköpsnummerID = 1
	,Property_Inköpspris = inköpIns.Inköp
	,FCObjectTypeID = 17
into #inköp_insert_final
from
	insikt.FCObject_Inköp fcInköp
inner join #inköp_insert inköpIns on
		fcInköp.FCProjectID = inköpIns.FCProjectID
		and fcInköp.FCVersionID = inköpIns.FCVersionID
		and fcInköp.Property_KontoID = inköpIns.KontoID

--select * from #inköp_insert_final

create table #inköp_insert_return (FCObjectID int,FCProjectID int, FCVersionID int, KontoID int,Inköp_Parent_ID int)


merge into [INSIKT_METROLIT_SYS].[dbo].[FCObject] as target
using #inköp_insert_final as source
on 1 = 0
when not matched then 
	insert ([FCObjectTypeID], [Name])
	values ([FCObjectTypeID], '-- FCObject stored in DW --')
output
	inserted.[ID] as FCObjectID 
	,source.[FCProjectID] as FCProjectID
	,source.[FCVersionID] as FCVersionID
	,source.[KontoID] as KontoID
	,source.[Inköp_Parent_ID] as Inköp_Parent_ID
into #inköp_insert_return ([FCObjectID], [FCProjectID],[FCVersionID],[KontoID],[Inköp_Parent_ID]);





INSERT INTO [insikt].[FCObject_Inköp_rader]
           ([FCObjectID]
           ,[FCProjectID]
           ,[FCVersionID]
           ,[CreatedByUserID]
           ,[CreatedDate]
           ,[Property_Inköp]
           ,[Property_InköpsnummerID]
           ,[Property_Inköpspris]
		   ,[Property_Avser]
		   ,[Property_I_prognos] 
          )
		  select
			[FCObjectID] = inköpReturn.FCObjectID
           ,[FCProjectID] = inköpReturn.FCProjectID
           ,[FCVersionID] = inköpReturn.FCVersionID
           ,[CreatedByUserID] = -1
           ,[CreatedDate] = GETUTCDATE()
           ,[Property_Inköp] = inköpFinal.Inköp_Parent_ID
           ,[Property_InköpsnummerID] = inköpFinal.Property_InköpsnummerID
           ,[Property_Inköpspris] = inköpFinal.Property_Inköpspris
		   ,[Property_Avser] = avsBelopp.avserBelopp
		   ,[Property_I_prognos] = 1
		   from
			#inköp_insert_final inköpFinal
			inner join #inköp_insert_return inköpReturn on
				inköpReturn.FCProjectID = inköpFinal.FCProjectID
				and inköpReturn.FCVersionID = inköpFinal.FCVersionID
				and inköpReturn.KontoID = inköpFinal.KontoID
				and inköpReturn.Inköp_Parent_ID = inköpFInal.Inköp_Parent_ID
			inner join #avserBelopp avsBelopp on
				avsBelopp.FCProjectID = inköpFinal.FCProjectID
				and avsBelopp.FCVersionID = inköpFinal.FCVersionID
				and avsBelopp.KontoID = inköpFinal.KontoID

		

			exec [dbo].[ETL_FCObject_Inköp_rader]
			exec [dbo].[ETL_FCObject_Inköp]
		

			 insert into [dbo].[FCProject_TriggerIncUpdateEvent]
            (
                [FCProjectID]
                ,[FCVersionID]
                ,[ProcessAdd_Inköp]
            )
            select distinct
                [FCProjectID] = FCProjectID
                ,[FCVersionID] = FCVersionID
                ,[ProcessAdd_Inköp] = 1
			from
				#inköp_insert_return
GO
