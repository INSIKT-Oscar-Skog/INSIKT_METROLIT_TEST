SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FCObject_TriggerIncUpdateEvent](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[TriggerEvent_FCObject_JusteradProjektKalkyl] [bit] NULL,
	[WaitForEvents] [bit] NULL,
	[UserID] [int] NULL,
	[CreateDate] [datetime] NOT NULL
) ON [PRIMARY]

GO
ALTER TABLE [dbo].[FCObject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCObject_TriggerIncUpdateEvent_TriggerEvent_FCObject_JusteradProjektKalkyl]  DEFAULT ((0)) FOR [TriggerEvent_FCObject_JusteradProjektKalkyl]
GO
ALTER TABLE [dbo].[FCObject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCObject_TriggerIncUpdateEvent_WaitForEvents]  DEFAULT ((0)) FOR [WaitForEvents]
GO
ALTER TABLE [dbo].[FCObject_TriggerIncUpdateEvent] ADD  CONSTRAINT [DF_FCObject_TriggerIncUpdateEvent_CreateDate]  DEFAULT (getutcdate()) FOR [CreateDate]
GO
