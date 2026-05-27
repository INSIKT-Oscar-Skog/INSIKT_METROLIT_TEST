
CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_TriggerEvent_Utfall] as
select
	[ID] = t.ID
	,[FCProjectID] = t.FCProjectID
from dbo.FCproject_TriggerIncUpdateEvent t
where
	t.ProcessAdd_Utfall = 1


