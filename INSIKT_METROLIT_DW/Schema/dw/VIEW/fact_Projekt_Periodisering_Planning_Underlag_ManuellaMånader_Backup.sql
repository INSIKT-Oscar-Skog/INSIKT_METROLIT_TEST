SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader_Backup] as
select
        [FCProjectID] = [f].[FCProjectID]
        ,[FCVersionID] = [f].[FCVersionID]
        ,[MonthID] = [f].[MonthID]
		,[KontoID] = [f].[KontoID]
        ,[PeriodiseratBelopp] = sum([f].[PeriodiseratBelopp])
        ,NrOfIncUpdateRows = sum([f].[NrOfIncUpdateRows])
        ,ManuellMånad = 1
from
    dw.fact_Projekt_Periodisering_Planning_Sum f
where
    abs(f.PeriodiseratBelopp) > 0.00001
group by
    [f].[FCProjectID]
    ,[f].[FCVersionID]
    ,[f].[MonthID]
	,[f].[KontoID]

GO
