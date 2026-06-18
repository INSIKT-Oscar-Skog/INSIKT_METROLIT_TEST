SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_JusteraProjektKalkyler_FactCDC_old](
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
	[Summa] [decimal](28, 8) NULL,
 CONSTRAINT [PK__fact_Jus__A70CE93549809B94] PRIMARY KEY CLUSTERED 
(
	[CDC_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_fact_JusteraProjektKalkyler_FactCDC_old_IncUpdate] ON [dw].[fact_JusteraProjektKalkyler_FactCDC_old]
(
	[IncUpdate] ASC
)
WHERE ([IncUpdate]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
