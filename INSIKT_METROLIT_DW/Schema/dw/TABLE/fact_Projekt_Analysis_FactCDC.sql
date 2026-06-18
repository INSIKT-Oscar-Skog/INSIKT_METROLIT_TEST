SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Analysis_FactCDC](
	[CDC_ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[AktuellPrognos] [numeric](28, 8) NULL,
	[PrevPrognos] [numeric](28, 8) NULL,
	[AktuellÄta] [numeric](28, 8) NULL,
	[PrevÄta] [numeric](28, 8) NULL,
	[AktuellBudget] [numeric](28, 8) NULL,
	[PrevBudget] [numeric](28, 8) NULL,
	[AktuellInköp] [numeric](28, 8) NULL,
	[PrevInköp] [numeric](28, 8) NULL,
PRIMARY KEY CLUSTERED 
(
	[CDC_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
