SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Resurser] as
select
	[ID]
	,[FCProjectID]
	,[ProcessAdd_Resurser]
from
	[dbo].[FCproject_TriggerIncUpdateEvent]
where
	[ProcessAdd_Resurser] = 1

GO
