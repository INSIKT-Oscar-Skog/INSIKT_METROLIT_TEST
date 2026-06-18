SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC_BU_20260126](
	[CDC_ID] [int] IDENTITY(1,1) NOT NULL,
	[ID] [int] NOT NULL,
	[FileID] [int] NOT NULL,
	[FCProjectID] [int] NULL,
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
	[Konto] [nvarchar](5) NULL,
	[PE-Konto] [nvarchar](5) NULL,
	[P2-Konto] [nvarchar](5) NULL,
	[Vikt] [decimal](28, 8) NULL,
	[Viktklass] [nvarchar](5) NULL,
	[kg CO2e] [decimal](28, 8) NULL,
	[CO2klass] [nvarchar](10) NULL,
	[KopplatKontoID] [int] NOT NULL,
	[IncUpdate] [int] NOT NULL,
	[FCObjectRadID] [int] NOT NULL,
	[Summa] [decimal](28, 8) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
