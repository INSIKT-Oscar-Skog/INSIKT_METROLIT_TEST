SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Tidrapport_BU_20260126](
	[AffärsområdeID] [int] NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[MonthID] [int] NOT NULL,
	[AnställdID] [int] NOT NULL,
	[Timmar] [decimal](28, 8) NULL
) ON [PRIMARY]

GO
