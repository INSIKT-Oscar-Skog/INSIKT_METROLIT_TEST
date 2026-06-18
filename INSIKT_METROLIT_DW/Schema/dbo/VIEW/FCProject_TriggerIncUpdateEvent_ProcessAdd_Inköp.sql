SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Inköp] as
select
	[ID]
	,[FCProjectID]
	,[FCVersionID]
	,[ProcessAdd_Inköp]	
from
	[dbo].[FCProject_TriggerIncUpdateEvent]
where
	[ProcessAdd_Inköp] = 1


GO
