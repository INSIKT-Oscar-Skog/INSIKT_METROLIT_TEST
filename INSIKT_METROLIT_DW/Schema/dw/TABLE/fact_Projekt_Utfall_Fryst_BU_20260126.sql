SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Utfall_Fryst_BU_20260126](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[MonthID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[Amount] [numeric](38, 8) NULL
) ON [PRIMARY]

GO
