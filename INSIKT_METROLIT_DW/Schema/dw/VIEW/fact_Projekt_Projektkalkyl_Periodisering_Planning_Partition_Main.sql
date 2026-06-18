SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create view [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Partition_Main] as

SELECT [ID]
      ,[FCProjectID]
      ,[FCVersionID]
      ,[KontoID]
      ,[Periodiseringsmetod]
      ,[Startdatum]
      ,[Slutdatum]
      ,[AuditUser]
      ,[AuditTime]
      ,[ExistsInWriteTable]
      ,[IncUpdate]
      ,[RowTypeID]
  FROM [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning]
where
	ExistsInWriteTable = 0
	and IncUpdate = 0

GO
