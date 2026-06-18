SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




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

GO
