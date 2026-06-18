SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessUpdate_INSIKTProjekt] as
select
	[ID]
	,[FCProjectID]
from
	dbo.FCproject_TriggerIncUpdateEvent
where
	[ProcessUpdate_INSIKTProjekt] = 1


GO
