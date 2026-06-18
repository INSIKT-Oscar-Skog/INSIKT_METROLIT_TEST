
CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessUpdate_INSIKTProjekt] as
select
	[ID]
	,[FCProjectID]
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	[ProcessUpdate_INSIKTProjekt] = 1


