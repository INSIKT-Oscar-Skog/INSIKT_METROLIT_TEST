SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Utilities_FactCDC](
	[CDC_ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[FCProjectStartMonthID] [decimal](18, 0) NULL,
	[FCProjectStartWritabilityMonthID] [decimal](18, 0) NULL,
	[FCProjectEndMonthID] [decimal](18, 0) NULL,
	[LastUtfallMonthID] [decimal](18, 0) NULL,
PRIMARY KEY CLUSTERED 
(
	[CDC_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
