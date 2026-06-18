SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [dw].[fact_Projekt_Betalplan_Planning_Partition_Main] as

SELECT [ID]
      ,[FCProjectID]
      ,[FCVersionID]
      ,[BetalplanRadID]
      ,[MonthID]
      ,[PlanningAmount]
      ,[AuditUser]
      ,[AuditTime]
      ,[ExistsInWriteTable]
      ,[IncUpdate]
      ,[RowTypeID]
  FROM [dw].[fact_Projekt_Betalplan_Planning]
where
	ExistsInWriteTable = 0
	and IncUpdate = 0
GO
