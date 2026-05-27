create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Fact_Projekt_Analysis] as
select
	[ID]
	,[FCProjectID]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[ProcessAdd_Fact_Projekt_Analysis] = 1

