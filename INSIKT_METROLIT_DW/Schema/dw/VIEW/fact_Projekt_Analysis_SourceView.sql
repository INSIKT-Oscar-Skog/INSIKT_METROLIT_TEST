SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [dw].[fact_Projekt_Analysis_SourceView] as
with source_fact as (
select
    [FCProjectID] = f.FCProjectID
    ,[KontoID] = f.KontoID
    ,[AktuellPrognos] = iif(f.FCVersionID = v.FCVersionID, f.Kalkyl, null)
    ,[PrevPrognos] = iif(f.FCVersionID = v.PrevFCVersionID, f.Kalkyl, null)
    ,[AktuellÄta] = NULL
    ,[PrevÄta] = NULL
    ,[AktuellBudget] = NULL
    ,[PrevBudget] = NULL
    ,[AktuellInköp] = NULL
    ,[PrevInköp] =  NULL


--select *
from
    [dw].[fact_Projekt_Planning_Sum] f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID
    inner join insikt.FCProject_Versions_CalcProcess calcprocess on
        calcprocess.FCProjectID = f.FCProjectID
        and calcprocess.FCVersionID = f.FCVersionID


UNION ALL


select
    [FCProjectID] = f.FCProjectID
    ,[KontoID] = f.KontoID
    ,[AktuellPrognos] = NULL
    ,[PrevPrognos] = NULL
    ,[AktuellÄta] = iif(f.FCVersionID = v.FCVersionID, f.ÄtaBelopp, null)
    ,[PrevÄta] = iif(f.FCVersionID = v.PrevFCVersionID, f.ÄtaBelopp, null)
    ,[AktuellBudget] = NULL
    ,[PrevBudget] = NULL
    ,[AktuellInköp] = NULL
    ,[PrevInköp] =  NULL

from
    [dw].[fact_Projekt_ÄTA] f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID
    inner join insikt.FCProject_Versions_CalcProcess calcprocess on
        calcprocess.FCProjectID = f.FCProjectID
        and calcprocess.FCVersionID = f.FCVersionID
   
UNION ALL

select
    [FCProjectID] = f.FCProjectID
    ,[KontoID] = f.KontoID
    ,[AktuellPrognos] = NULL
    ,[PrevPrognos] = NULL
    ,[AktuellÄta] = NULL
    ,[PrevÄta] = NULL
    ,[AktuellBudget] = iif(f.FCVersionID = v.FCVersionID, f.Belopp, null)
    ,[PrevBudget] =    iif(f.FCVersionID = v.PrevFCVersionID, f.Belopp, null)
    ,[AktuellInköp] = NULL
    ,[PrevInköp] =  NULL


from
    [dw].[fact_Projekt_Budget] f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID
    inner join insikt.FCProject_Versions_CalcProcess calcprocess on
        calcprocess.FCProjectID = f.FCProjectID
        and calcprocess.FCVersionID = f.FCVersionID



UNION ALL

select
    [FCProjectID] = f.FCProjectID
    ,[KontoID] = f.KontoID
    ,[AktuellPrognos] = NULL
    ,[PrevPrognos] = NULL
    ,[AktuellÄta] = NULL
    ,[PrevÄta] = NULL
    ,[AktuellBudget] = NULL
    ,[PrevBudget] =  NULL
    ,[AktuellInköp] = iif(f.FCVersionID = v.FCVersionID, f.InköpsvinstBelopp, null)
    ,[PrevInköp] =  iif(f.FCVersionID = v.PrevFCVersionID, f.InköpsvinstBelopp, null)


from
    [dw].[fact_Projekt_Inköp] f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID
    inner join insikt.FCProject_Versions_CalcProcess calcprocess on
        calcprocess.FCProjectID = f.FCProjectID
        and calcprocess.FCVersionID = f.FCVersionID


)
select
   FCProjectID = f.FCProjectID
   ,KontoID = f.KontoID
    ,AktuellPrognos = sum(f.AktuellPrognos)
    ,PrevPrognos = sum(f.PrevPrognos)
    ,AktuellÄta = sum(f.AktuellÄta)
    ,PrevÄta = sum(f.PrevÄta)
    ,AktuellBudget = sum(f.AktuellBudget)
    ,PrevBudget = sum(f.PrevBudget)
    ,AktuellInköp = sum(f.AktuellInköp)
    ,PrevInköp = sum(f.PrevInköp)

from
    source_fact f
group by
    f.FCProjectID
    ,f.KontoID





GO
