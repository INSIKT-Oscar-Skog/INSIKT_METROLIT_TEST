SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_JusteradProjektKalkyl] as
select
	[ID]
	,FCProjectID
	,FCVersionID
	-- select * 
from
	dbo.FCproject_TriggerIncUpdateEvent t
where
	t.TriggerEvent_FCProject_JusteradProjektKalkyl = 1

GO
