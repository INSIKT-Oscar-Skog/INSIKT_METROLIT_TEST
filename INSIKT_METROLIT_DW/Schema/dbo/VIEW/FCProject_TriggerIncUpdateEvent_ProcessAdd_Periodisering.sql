SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Periodisering] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[ProcessAdd_Periodisering]
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	[ProcessAdd_Periodisering] = 1

GO
