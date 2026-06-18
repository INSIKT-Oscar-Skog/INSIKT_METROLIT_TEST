SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_TriggerEvent_Utilities] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[ProcessAdd_Utilities]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[ProcessAdd_Utilities] = 1


GO
