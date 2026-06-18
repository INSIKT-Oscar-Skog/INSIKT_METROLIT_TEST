SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


 

CREATE view [dw].[fact_Resultat_Planning_Partition_Main] as
select
	[ID] = f.[ID]
	,[PlanningVersionID] = f.[PlanningVersionID]
	,[PostingDateID] = f.[PostingDateID]
	,[Organisation_LeafID] = f.[Organisation_LeafID]
 
	,[BolagID] = f.[BolagID]
 
	,[KontoID] = f.[KontoID]
	,[PlanningAmount] = f.[PlanningAmount]
	,[PlanningQuantity] = f.[PlanningQuantity]
	,[AuditUser] = f.[AuditUser]
	,[AuditTime] = f.[AuditTime]
	,[ExistsInWriteTable] = f.[ExistsInWriteTable]
	,[IncUpdate] = f.[IncUpdate]
	,[RowTypeID] = f.[RowTypeID]
from
	[dw].[fact_Resultat_Planning] f
where
	f.ExistsInWriteTable = 0
	and f.IncUpdate = 0

GO
