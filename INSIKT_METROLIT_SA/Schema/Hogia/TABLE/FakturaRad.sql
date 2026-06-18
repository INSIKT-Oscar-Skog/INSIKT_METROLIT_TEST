SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [Hogia].[FakturaRad](
	[FakturaNrPrefix] [smallint] NULL,
	[FakturaNr] [money] NULL,
	[RadNr] [smallint] NULL,
	[ArtikelNr] [varchar](20) NULL,
	[Momssats] [money] NULL,
	[Antal] [money] NULL,
	[Apris] [money] NULL,
	[Rabatt] [money] NULL,
	[TotalPris] [money] NULL,
	[tText] [varchar](60) NULL,
	[Konto] [int] NULL,
	[Projekt] [money] NULL,
	[UnderProjekt] [money] NULL,
	[Momsbelopp] [money] NULL,
	[Status] [smallint] NULL,
	[Momskod] [smallint] NULL,
	[RadTyp] [smallint] NULL,
	[Saljare] [decimal](18, 0) NULL,
	[Enhet] [varchar](6) NULL,
	[FakturaTyp] [smallint] NULL,
	[KontaktNr] [varchar](20) NULL,
	[TypAU] [smallint] NULL,
	[Kommentar] [int] NULL,
	[ExtraText] [int] NULL,
	[Medarbetare] [decimal](18, 0) NULL,
	[FakturaAvgift] [smallint] NOT NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
	[Inkopspris] [money] NULL,
	[Valuta] [varchar](3) NULL,
	[Kurs] [money] NULL,
	[APrisUtl] [money] NULL,
	[TotalPrisUtl] [money] NULL,
	[MomsBeloppUtl] [money] NULL,
	[Dim1Nr] [int] NULL,
	[Dim2Nr] [int] NULL,
	[VinstBelopp] [money] NULL,
	[KonteringPaIngArtiklar] [bit] NULL,
	[Row_Version] [timestamp] NOT NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
