CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Tidrapport] as
select
	[ID]
	,[FCProjectID]
from
	[dbo].[FCproject_TriggerIncUpdateEvent]
where
	[ProcessAdd_Tidrapport] = 1


