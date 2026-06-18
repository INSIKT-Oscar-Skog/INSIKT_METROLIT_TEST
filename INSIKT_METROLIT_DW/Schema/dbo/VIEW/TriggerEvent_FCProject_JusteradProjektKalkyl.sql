SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[TriggerEvent_FCProject_JusteradProjektKalkyl] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[TriggerEvent_FCProject_JusteradProjektKalkyl]
-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent t
where 
	t.TriggerEvent_FCProject_JusteradProjektKalkyl = 1


GO
