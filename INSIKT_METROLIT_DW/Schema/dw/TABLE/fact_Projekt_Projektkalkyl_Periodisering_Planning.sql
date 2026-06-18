SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[Periodiseringsmetod] [int] NULL,
	[Startdatum] [int] NULL,
	[Slutdatum] [int] NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[ExistsInWriteTable] [bit] NOT NULL,
	[IncUpdate] [bit] NOT NULL,
	[RowTypeID] [smallint] NOT NULL,
 CONSTRAINT [PK_fact_Projekt_Projektkalkyl_Periodisering_Planning] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_fact_Projekt_Projektkalkyl_Periodisering_Planning_IncUpdate] ON [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning]
(
	[IncUpdate] ASC
)
WHERE ([IncUpdate]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Projektkalkyl_Periodisering_Planning_AuditTime]  DEFAULT (getdate()) FOR [AuditTime]
GO
ALTER TABLE [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Projektkalkyl_Periodisering_Planning_ExistsInWriteTable]  DEFAULT ((0)) FOR [ExistsInWriteTable]
GO
ALTER TABLE [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Projektkalkyl_Periodisering_Planning_IncUpdate]  DEFAULT ((1)) FOR [IncUpdate]
GO
