SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [Hogia].[Konto](
	[Nr] [int] NULL,
	[Namn] [varchar](30) NULL,
	[Varugrupp] [int] NULL,
	[Momskod] [smallint] NULL,
	[Projekt] [smallint] NOT NULL,
	[Spec] [smallint] NOT NULL,
	[SpecText] [smallint] NOT NULL,
	[Antal] [smallint] NOT NULL,
	[Avd] [smallint] NOT NULL,
	[Kredit] [smallint] NOT NULL,
	[Debet] [smallint] NOT NULL,
	[Typ] [smallint] NULL,
	[SRUKod1] [smallint] NULL,
	[SRUKod2] [smallint] NULL,
	[SRUKod3] [smallint] NULL,
	[Valuta] [varchar](3) NULL,
	[KortNr] [varchar](4) NULL,
	[Reskontrakonto] [smallint] NOT NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
	[Periodkonto] [smallint] NULL,
	[iInventory] [smallint] NULL,
	[AutoSign] [bit] NOT NULL,
	[AdditionalName] [varchar](30) NOT NULL,
	[FinancialYearID] [smallint] NOT NULL,
	[DefinitiveAccount] [int] NOT NULL,
	[Row_Version] [timestamp] NOT NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
