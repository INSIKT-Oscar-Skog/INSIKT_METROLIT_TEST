



  create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_ÄTA] as
select
	[ID]
	,FCProjectID
	,FCVersionID
	-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	ProcessAdd_ÄTA = 1

