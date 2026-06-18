


create   VIEW [dbo].[FCProject_TriggerIncUpdateEvent_Kostnader] as
select
	[ID]
	,FCProjectID
	,FCVersionID
-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent t
where
	t.TriggerEvent_FCProject_Kostnader = 1

