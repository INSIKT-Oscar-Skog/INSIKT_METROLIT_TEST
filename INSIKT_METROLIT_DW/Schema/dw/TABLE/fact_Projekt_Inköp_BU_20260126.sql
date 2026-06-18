SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Inköp_BU_20260126](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[InköpsvinstBelopp] [decimal](18, 6) NULL
) ON [PRIMARY]

GO
