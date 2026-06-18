SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- select * from [dw].[fact_Projekt_Betalplan_Planning_Sum_Belopp_Total]

CREATE view [dw].[fact_Projekt_Betalplan_Planning_Sum_Belopp_Total] as
with
CalculationParams
as
(
    select
        FCProjectID = fcp.FCProjectID
        ,InneståendeProcent = fcp.InnehålletBelopp
        ,InneStåendeGränsPct = fcp.TotaltInnehålletBelopp
    -- select *
    from 
        dw.base_FCProject fcp
)
,PlannedPeriods
as
(
    select
        FCProjectID = f.FCProjectID
        ,FCVersionID = f.FCVersionID
        ,MonthID = f.MonthID
        ,[PlanBelopp] = sum(f.[PlanningAmount])
        ,InneståendeBelopp = sum(f.[PlanningAmount]) * params.InneståendeProcent
        ,FaktureratBelopp = sum(f.[PlanningAmount]) * (1 - params.InneståendeProcent)
    from
        dw.fact_Projekt_Betalplan_Planning_Sum f
        inner join CalculationParams params on 
            f.FCProjectID = params.FCProjectID
        inner join dw.base_FCProject fcp on 
            fcp.FCProjectID = f.FCProjectID
    where
       ( f.BetalplanRadID between 3 and 52 
	   or f.BetalplanRadID > 60)
		and f.MonthID < 209901
    group by
        f.FCProjectID
        ,f.FCVersionID
        ,f.MonthID
        ,f.AuditUser
        ,f.AuditTime
        ,f.ExistsInWriteTable
        ,f.IncUpdate
        ,f.RowTypeID
        ,params.InneståendeProcent
        ,fcp.AnvändInnestående
)
,PlannedProjectVersions as
(
    select distinct
        f.FCProjectID
        ,f.FCVersionID
    from
        PlannedPeriods f
)
,AllProjectMonths as
(
    select
        FCProjectID = f.FCProjectID
        ,FCVersionID = f.FCVersionID
        ,MonthID = t.MonthID
    from
        PlannedProjectVersions f
        inner join dw.fact_Projekt_Utilities utils on
            utils.FCProjectID = f.FCProjectID
            and utils.FCVersionID = f.FCVersionID
        inner join dw.dim_Time t on
            t.MonthID between utils.FCProjectStartMonthID and utils.FCProjectEndMonthID
            and t.[Day] = 1
)
,TotalSum
as
(
    select
        FCProjectID = allPeriods.FCProjectID
        ,FCVersionID = allPeriods.FCVersionID
        ,MonthID = allPeriods.MonthID
        ,InneståendeGräns = sum(f.planbelopp) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID) * params.InneStåendeGränsPct
        ,InneståendeUppnått = -- iif(f.InneståendeBeloppAcc > f.KontraktsSumma* 0.05,1, null) but use the sum
            case
                when sum(f.InneståendeBelopp) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID order by allPeriods.MonthID) > sum(f.PlanBelopp) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID)* 0.05
                then 1
                else null
            end
        ,KontraktsSumma = fcp.Kontraktsumma
        ,[PlanBelopp] = isnull(f.PlanBelopp, 0e0)
        ,PlanBeloppAcc = sum(isnull(f.PlanBelopp, 0e0)) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID order by allPeriods.MonthID)
        ,InneståendeBelopp = isnull(f.InneståendeBelopp, 0e0)
        ,InneståendeBeloppAcc = sum(isnull(f.InneståendeBelopp, 0e0)) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID order by allPeriods.MonthID)
        ,FaktureratBelopp = isnull(f.FaktureratBelopp, 0e0)
        ,FaktureratBeloppAcc = sum(isnull(f.FaktureratBelopp, 0e0)) over (partition by allPeriods.FCProjectID, allPeriods.FCVersionID order by allPeriods.MonthID)
    from
        PlannedPeriods f
        inner join CalculationParams params on 
            f.FCProjectID = params.FCProjectID
        right join AllProjectMonths allPeriods on
                allPeriods.FCProjectID = f.FCProjectID
                and allPeriods.FCVersionID = f.FCVersionID
                and allPeriods.MonthID = f.MonthID
        inner join dw.base_FCProject fcp on 
            fcp.FCProjectID = allPeriods.FCProjectID
)
,InneståendeBeloppJustering as
(
select
    -- [f].[FCProjectID]
    -- ,[f].[FCVersionID]
    -- ,[f].[BetalplanRadID]
    -- ,[f].[MonthID]
    -- ,[f].[PlanningAmount]
    [f].[FCProjectID]
    ,[f].[FCVersionID]
    ,[f].[MonthID]
    ,[f].[KontraktsSumma]
    -- ,InneståendeUppnått = [f].[InneståendeUppnått]
    -- ,PrevInneståendeUppnått = lag(f.InneståendeUppnått) over (partition by f.FCProjectID, f.FCVersionID order by f.MonthID)

    ,Inneståendegräns = f.InneståendeGräns
    ,[f].[PlanBelopp]
    ,[f].[PlanBeloppAcc]
    -- ,InneståendeUppnått = iif(f.InneståendeBeloppAcc > f.InneståendeGräns,1, null)
    ,InneståendeBelopp = 
            case when 
                    f.InneståendeBeloppAcc > f.InneståendeGräns 
                    and f.InneståendeUppnått = 1 
                    and  lag(f.InneståendeUppnått) over (partition by f.FCProjectID, f.FCVersionID order by f.MonthID) is null
                then 
                    f.InneståendeGräns - (f.inneståendeBeloppAcc - f.InneståendeBelopp)
                when
                    f.InneståendeBeloppAcc <= f.InneståendeGräns
                then 
                    f.InneståendeBelopp
                else
                    0
            end
    -- ,[f].[InneståendeBelopp]
    -- ,[f].[InneståendeBeloppAcc]
    -- ,[f].[FaktureratBelopp]
    -- ,[f].[FaktureratBeloppAcc]
from
    TotalSum f
-- where
--     f.FCProjectID = 39
--     and f.MonthID > 202504
    -- f.[PlanningAmount] is not null
)
,BeräknadeTotaler as
(
select
    [f].[FCProjectID]
    ,[f].[FCVersionID]
    ,[f].[MonthID]
    ,[f].[KontraktsSumma]
    ,[f].[Inneståendegräns]
    ,[f].[PlanBelopp]
    ,[f].[PlanBeloppAcc]
    ,[f].[InneståendeBelopp]
    ,[InneståendeBeloppAcc] = sum(f.InneståendeBelopp) over (partition by f.FCProjectID, f.FCVersionID order by f.MonthID)
    ,FaktureratBelopp = [f].[PlanBelopp] - [f].[InneståendeBelopp]
    ,FaktureratBeloppAcc = sum([f].[PlanBelopp] - [f].[InneståendeBelopp]) over (partition by f.FCProjectID, f.FCVersionID order by f.MonthID)
from
    InneståendeBeloppJustering f
)
,TotalCalculations
as
(
    --
    --  Beräkningar
    --
    --  select * from dw.base_BetalplanRad where betalplanradid > 52
    --  BetalplanRadID > 52 innehåller summeringsrader som beräknas enligt nedan:
    --
    --  53 - Kontraktssumma / Fördelat
    --      - Summa samtliga rader
    --  54 - Innestående till godkänd slutbesiktning (10%)
    --      - % av kontraktssumma
    --  55 - Ackumulerat innestående
    --      - ack 54
    --  56 - Utbetalning efter godkänd slutbesiktning 5%
    --      - summa tot 54
    --  57 - Kontraktssumma
    --      - summa tot 53
    --  58 - Faktureringsbelopp
    --      - 54 - 53
    --  59 - Summa upparbetat
    --      - ack 53
    --  60 - Summa fakturerat
    --      - ack 58
    select
        [f].[FCProjectID]
        ,[f].[FCVersionID]
        ,BetalplanRadID = b.BetalplanRadID
        ,[f].[MonthID]
        ,[PlanningAmount] =
            case b.BetalplanRadID
                when 53
                then f.PlanBelopp
                when 54
                then f.InneståendeBelopp
                when 55
                then f.InneståendeBeloppAcc
                when 56
                then null -- sumsum innestående id 54
                when 57
                then f.KontraktsSumma -- sumsum planbelopp id 53
                when 58
                then f.FaktureratBelopp
                when 59
                then f.PlanBeloppAcc
                when 60
                then f.FaktureratBeloppAcc
            else
                0e0
            end
    -- ,[f].[PlanBelopp]
    -- ,[f].[PlanBeloppAcc]
    -- ,[f].[InneståendeBelopp]
    -- ,[f].[InneståendeBeloppAcc]
    -- ,[f].[FaktureratBelopp]
    -- ,[f].[FaktureratBeloppAcc]
    from
        BeräknadeTotaler f
            inner join dw.base_BetalplanRad b on
                b.BetalplanRadID between 53 and 60
)
-- select * from PlannedPeriods
-- - -- select * from BeräknadeTotaler
select
    [f].[FCProjectID],
    [f].[FCVersionID],
    [f].[BetalplanRadID],
    [f].[MonthID],
    [f].[PlanningAmount]
from
    TotalCalculations f

GO
