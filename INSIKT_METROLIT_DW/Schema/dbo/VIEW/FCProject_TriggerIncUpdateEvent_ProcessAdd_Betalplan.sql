



create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Betalplan] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[ProcessAdd_Betalplan]
-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	[ProcessAdd_Betalplan] = 1


