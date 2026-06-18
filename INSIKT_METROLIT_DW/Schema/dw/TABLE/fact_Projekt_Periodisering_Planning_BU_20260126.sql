SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Periodisering_Planning_BU_20260126](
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
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
