SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Utilities_Backup_20260119](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[FCProjectStartMonthID] [decimal](18, 0) NULL,
	[FCProjectStartWritabilityMonthID] [decimal](18, 0) NULL,
	[FCProjectEndMonthID] [decimal](18, 0) NULL,
	[LastUtfallMonthID] [decimal](18, 0) NULL
) ON [PRIMARY]

GO
