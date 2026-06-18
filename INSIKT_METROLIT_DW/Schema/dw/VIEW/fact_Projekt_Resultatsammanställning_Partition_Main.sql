SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




create view [dw].[fact_Projekt_Resultatsammanställning_Partition_Main] as
select
       [ID]
      ,[FCProjectID]
      ,[FCVersionID]
      ,[ResultatsammanställningID]
      ,[RSBelopp]
      ,[RSKlar]
      ,[AuditUser]
      ,[AuditTime]
      ,[ExistsInWriteTable]
      ,[IncUpdate]
      ,[RowTypeID]
from
    [dw].[fact_Projekt_Resultatsammanställning] f
where
    f.IncUpdate = 0
    and f.ExistsInWriteTable = 0

GO
