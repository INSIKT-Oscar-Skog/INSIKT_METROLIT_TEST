SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FCProject_TriggerIncUpdateEvent](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NULL,
	[FCVersionID] [int] NULL,
	[ProcessUpdate_INSIKTProjekt] [bit] NULL,
	[ProcessAdd_Utfall] [bit] NULL,
	[ProcessAdd_Utilities] [bit] NULL,
	[ProcessAdd_Periodisering] [bit] NULL,
	[ProcessAdd_Fact_Projekt_Analysis] [bit] NULL,
	[ProcessAdd_Inköp] [bit] NULL,
	[ProcessAdd_Tidrapport] [int] NULL,
	[ProcessAdd_Budget] [int] NULL,
	[ProcessAdd_Betalplan] [bit] NULL,
	[ProcessAdd_ÄTA] [bit] NULL,
	[TriggerEvent_FCProject_JusteradProjektKalkyl] [bit] NULL,
	[TriggerEvent_Resultatsammanställning] [bit] NULL,
	[TriggerEvent_Prognos_Tider] [bit] NULL,
	[TriggerEvent_FCProject_Kostnader] [bit] NULL,
	[TriggerEvent_FCProject_Kontaktssumma] [bit] NULL,
	[WaitForEvents] [bit] NULL,
	[UserID] [int] NULL,
	[CreateDate] [datetime] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessUpdate_INSIKTProjekt]  DEFAULT ((0)) FOR [ProcessUpdate_INSIKTProjekt]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Utfall]  DEFAULT ((0)) FOR [ProcessAdd_Utfall]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Utilities]  DEFAULT ((0)) FOR [ProcessAdd_Utilities]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Periodisering]  DEFAULT ((0)) FOR [ProcessAdd_Periodisering]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Fact_Projekt_Analysis]  DEFAULT ((0)) FOR [ProcessAdd_Fact_Projekt_Analysis]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Inköp]  DEFAULT ((0)) FOR [ProcessAdd_Inköp]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Tidrapport]  DEFAULT ((0)) FOR [ProcessAdd_Tidrapport]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Budget]  DEFAULT ((0)) FOR [ProcessAdd_Budget]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_Betalplan_Tidsbunden]  DEFAULT ((0)) FOR [ProcessAdd_Betalplan]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_ProcessAdd_ÄTA]  DEFAULT ((0)) FOR [ProcessAdd_ÄTA]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_TriggerEvent_FCObject_JusteradProjektKalkyl]  DEFAULT ((0)) FOR [TriggerEvent_FCProject_JusteradProjektKalkyl]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_TriggerEvent_Resultatsammanställning]  DEFAULT ((0)) FOR [TriggerEvent_Resultatsammanställning]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_TriggerEvent_FCProject_Kostnader]  DEFAULT ((0)) FOR [TriggerEvent_FCProject_Kostnader]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_TriggerIncUpdateEvent_TriggerEvent_FCProject_Kontaktssumma]  DEFAULT ((0)) FOR [TriggerEvent_FCProject_Kontaktssumma]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCproject_TriggerIncUpdateEvent_WaitForEvents]  DEFAULT ((0)) FOR [WaitForEvents]
GO
ALTER TABLE [dbo].[FCProject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCProject_Event_CreateDate_F0]  DEFAULT (getdate()) FOR [CreateDate]
GO
