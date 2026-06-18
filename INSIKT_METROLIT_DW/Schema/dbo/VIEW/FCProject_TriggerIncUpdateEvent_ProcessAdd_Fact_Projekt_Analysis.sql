SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create VIEW [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Fact_Projekt_Analysis] as
select
	[ID]
	,[FCProjectID]
from
	[dbo].[FCProject_TriggerIncUpdateEvent] f
where
	[ProcessAdd_Fact_Projekt_Analysis] = 1

GO
