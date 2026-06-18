SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Periodisering_Planning](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[MonthID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[PeriodiseratBelopp] [decimal](28, 8) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[ExistsInWriteTable] [bit] NOT NULL,
	[IncUpdate] [bit] NOT NULL,
	[IncUpdateAnalysis] [bit] NOT NULL,
	[RowTypeID] [smallint] NOT NULL,
 CONSTRAINT [PK__fact_Pro__3214EC27A4B5202A] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_fact_Projekt_Periodisering_Planning_IncUpdate] ON [dw].[fact_Projekt_Periodisering_Planning]
(
	[IncUpdate] ASC
)
WHERE ([IncUpdate]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[fact_Projekt_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Periodisering_Planning_AktivitetID]  DEFAULT ((-5)) FOR [KontoID]
GO
ALTER TABLE [dw].[fact_Projekt_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Periodisering_Planning_IncUpdate]  DEFAULT ((1)) FOR [IncUpdate]
GO
ALTER TABLE [dw].[fact_Projekt_Periodisering_Planning] ADD  CONSTRAINT [DF_fact_Projekt_Periodisering_Planning_IncUpdateAnalysis]  DEFAULT ((1)) FOR [IncUpdateAnalysis]
GO
