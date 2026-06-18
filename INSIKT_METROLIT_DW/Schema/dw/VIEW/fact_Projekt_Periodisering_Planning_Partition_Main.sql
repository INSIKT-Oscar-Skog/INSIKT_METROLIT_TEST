SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_Periodisering_Planning_Partition_Main] as
select
    [f].[ID]
    ,[f].[FCProjectID]
    ,[f].[FCVersionID]
    ,[f].[MonthID]
	,[f].[KontoID]
    ,[f].[PeriodiseratBelopp]
    ,[f].[AuditUser]
    ,[f].[AuditTime]
    ,[f].[ExistsInWriteTable]
    ,[f].[IncUpdate]
    ,[f].[IncUpdateAnalysis]
    ,[f].[RowTypeID]
from
    [dw].[fact_Projekt_Periodisering_Planning] f
where
    f.IncUpdate = 0
    and f.ExistsInWriteTable = 0

GO
