SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_JusteraProjektKalkyler](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FileID] [int] NOT NULL,
	[FCProjectID] [int] NULL,
	[Kapitel] [nvarchar](max) NULL,
	[Kalkylpost] [nvarchar](12) NULL,
	[Identitet] [nvarchar](max) NULL,
	[Sorteringssiffra] [nvarchar](12) NULL,
	[ArtikelNr] [nvarchar](12) NULL,
	[Benämning] [nvarchar](max) NULL,
	[Mängd] [decimal](28, 8) NULL,
	[Enhet] [nvarchar](12) NULL,
	[Material] [decimal](28, 8) NULL,
	[Grossist] [nvarchar](12) NULL,
	[Tid] [decimal](28, 8) NULL,
	[UE] [decimal](28, 8) NULL,
	[Rabatt] [decimal](28, 8) NULL,
	[Spill] [decimal](28, 8) NULL,
	[Yrke] [nvarchar](12) NULL,
	[Konto] [nvarchar](12) NULL,
	[PE-Konto] [nvarchar](12) NULL,
	[P2-Konto] [nvarchar](12) NULL,
	[Vikt] [decimal](28, 8) NULL,
	[Viktklass] [nvarchar](12) NULL,
	[kg CO2e] [decimal](28, 8) NULL,
	[CO2klass] [nvarchar](12) NULL,
	[KopplatKontoID] [int] NOT NULL,
	[IncUpdate] [int] NOT NULL,
	[FCObjectRadID] [int] NOT NULL,
	[Summa] [decimal](28, 8) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_fact_JusteraProjektKalkyler_IncUpdate] ON [dw].[fact_JusteraProjektKalkyler]
(
	[IncUpdate] ASC
)
WHERE ([IncUpdate]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
