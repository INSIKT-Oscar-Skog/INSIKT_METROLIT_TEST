SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Analysis_BU_20260126](
	[FCProjectID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[AktuellPrognos] [numeric](28, 8) NULL,
	[PrevPrognos] [numeric](28, 8) NULL,
	[AktuellÄta] [numeric](28, 8) NULL,
	[PrevÄta] [numeric](28, 8) NULL,
	[AktuellBudget] [numeric](28, 8) NULL,
	[PrevBudget] [numeric](28, 8) NULL,
	[AktuellInköp] [numeric](28, 8) NULL,
	[PrevInköp] [numeric](28, 8) NULL
) ON [PRIMARY]

GO
