CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Utfall] as
select
	[ID]
	,[FCProjectID]
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	[ProcessAdd_Utfall] = 1


