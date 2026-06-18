SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_Periodisering_Planning_Underlag_Utfall_Backup] as
with facttable as
(
    select
        [f].[FCProjectID]
		,f.KontoID
        ,[f].[Amount]
        ,[f].[MonthID]
    from
        dw.fact_Resultat_Projekt f
)
select
    f.FCProjectID
	,f.KontoID
    ,Amount = sum(f.Amount)
    ,MonthID = max(max(f.monthID)) over(partition by f.FCProjectID)-- Månad efter senaste utfallsmånaden
from
    facttable f
group by
    f.FCProjectID
	,f.KontoID

GO
