SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [import].[Wikells_Worktable](
	[Kapitel] [nvarchar](max) NULL,
	[Kalkylpost] [nvarchar](10) NULL,
	[Identitet] [nvarchar](max) NULL,
	[Sorteringssiffra] [nvarchar](10) NULL,
	[ArtikelNr] [nvarchar](10) NULL,
	[Benämning] [nvarchar](max) NULL,
	[Mängd] [decimal](28, 8) NULL,
	[Enhet] [nvarchar](10) NULL,
	[Material] [decimal](28, 8) NULL,
	[Grossist] [nvarchar](10) NULL,
	[Tid] [decimal](28, 8) NULL,
	[UE] [decimal](28, 8) NULL,
	[Rabatt] [decimal](28, 8) NULL,
	[Spill] [decimal](28, 8) NULL,
	[Yrke] [nvarchar](10) NULL,
	[Konto] [nvarchar](10) NULL,
	[PE-Konto] [nvarchar](10) NULL,
	[P2-Konto] [nvarchar](10) NULL,
	[Vikt] [nvarchar](10) NULL,
	[Viktklass] [nvarchar](10) NULL,
	[kg CO2e] [decimal](28, 8) NULL,
	[CO2klass] [nvarchar](10) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
