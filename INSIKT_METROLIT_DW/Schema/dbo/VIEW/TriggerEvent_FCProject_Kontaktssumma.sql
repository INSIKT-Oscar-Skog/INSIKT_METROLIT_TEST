SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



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

GO
