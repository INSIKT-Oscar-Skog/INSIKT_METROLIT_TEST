






create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_TriggerEvent_Utilities] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[ProcessAdd_Utilities]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[ProcessAdd_Utilities] = 1


