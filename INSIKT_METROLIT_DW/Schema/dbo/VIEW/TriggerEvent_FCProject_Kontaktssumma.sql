


CREATE   VIEW [dbo].[TriggerEvent_FCProject_Kontaktssumma] as
select
	[ID]
	,FCProjectID
	,FCVersionID
-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent t
where
	t.TriggerEvent_FCProject_Kontaktssumma = 1

