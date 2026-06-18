








create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_TriggerEvent_Prognos_Tider] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[TriggerEvent_Prognos_Tider]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[TriggerEvent_Prognos_Tider] = 1


