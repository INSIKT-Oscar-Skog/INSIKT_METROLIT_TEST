



  create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Budget] as
select
	[ID]
	,FCProjectID
	,FCVersionID
	-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	ProcessAdd_Budget = 1

