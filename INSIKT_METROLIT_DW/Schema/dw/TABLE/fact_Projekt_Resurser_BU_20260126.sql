SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Resurser_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[AnställdID] [int] NOT NULL,
	[FiscalPeriodID] [int] NOT NULL,
	[Tjänsteman/Arbetare] [decimal](18, 0) NULL,
	[À-pris] [decimal](18, 6) NULL,
	[Schablon] [decimal](18, 6) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
