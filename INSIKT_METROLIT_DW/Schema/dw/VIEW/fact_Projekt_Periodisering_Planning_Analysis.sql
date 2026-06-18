SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE view [dw].[fact_Projekt_Periodisering_Planning_Analysis] as
--
-- Analys av periodisering
-- Utfall beräknas med hjälp av dw.fact_Projekt_Utilities i MDX och bryter på writabilitymonthid
--
select
    [ID] = f.ID
    ,[FCProjectID] = f.FCProjectID
    ,[FCVersionID] = f.FCVersionID
    ,[MonthID] = f.MonthID
    ,[DateID] = f.MonthID * 100 + 1
    ,[KontoID] = f.KontoID
    ,[AktuelltPeriodiseratBelopp] = iif(f.FCVersionID = v.FCVersionID, f.PeriodiseratBelopp, null)
    ,[PrevPeriodiseratBelopp] = iif(f.FCVersionID = v.PrevFCVersionID, f.PeriodiseratBelopp, null)
    ,[PeriodiseratBelopp] = f.PeriodiseratBelopp
    ,[IncUpdate]
    ,[RowTypeID] = 391
-- select *
from
    [dw].[fact_Projekt_Periodisering_Planning] f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID
union all
select
    [ID] = -1 -- Negativ ID då dessa rader ej kan hanteras inkrementellt
    ,[FCProjectID] = f.FCProjectID
    ,[FCVersionID] = f.FCVersionID
    ,[MonthID] = f.MonthID
    ,[DateID] = f.MonthID * 100 + 1
    ,[KontoID] = f.KontoID
    ,[AktuelltPeriodiseratBelopp] = iif(f.FCVersionID = v.FCVersionID, f.BeräknatPeriodiseratBelopp, null)
    ,[PrevPeriodiseratBelopp] = iif(f.FCVersionID = v.PrevFCVersionID, f.BeräknatPeriodiseratBelopp, null)
    ,[PeriodiseratBelopp] = f.BeräknatPeriodiseratBelopp
    ,[IncUpdate] = 0 -- Dessa rader ska ej påverka inkrementell laddning
    ,[RowTypeID] = 392
from
    dw.fact_Projekt_Periodisering_Planning_Calc f
    inner join insikt.FCProject_Versions v on
        f.FCProjectID = v.FCProjectID

--union all
--select
--    [ID] = -1
--    ,[FCProjectID] = f.FCProjectID
--    ,[FCVersionID] = u.FCVersionID
--    ,[MonthID] = f.MonthID
--    ,[DateID] = f.MonthID * 100 + 1
--    ,[KontoID] = f.KontoID
--    ,[AktuelltPeriodiseratBelopp] = iif(u.FCVersionID = v.FCVersionID, f.Amount, null)
--    ,[PrevPeriodiseratBelopp] = iif(u.FCVersionID = v.PrevFCVersionID, f.Amount, null)
--    ,[PeriodiseratBelopp] = f.Amount
--    ,[IncUpdate] = 0
--    ,[RowTypeID] = 393
--from
--    dw.fact_Projekt_Utfall f
--    inner join dw.fact_Projekt_Utilities u on
--        u.FCProjectID = f.FCProjectID
--    inner join insikt.FCProject_Versions v on
--        u.FCProjectID = v.FCProjectID
--where
--    f.MonthID < u.FCProjectStartWritabilityMonthID

    

GO
