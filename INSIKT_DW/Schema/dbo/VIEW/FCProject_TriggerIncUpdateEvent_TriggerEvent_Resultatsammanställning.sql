







create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_TriggerEvent_Resultatsammanställning] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[TriggerEvent_Resultatsammanställning]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[TriggerEvent_Resultatsammanställning] = 1


