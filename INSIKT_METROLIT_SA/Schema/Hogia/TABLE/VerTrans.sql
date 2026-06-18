SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [Hogia].[VerTrans](
	[Serie] [varchar](1) NULL,
	[Vernr] [int] NULL,
	[VerDatum] [datetime] NULL,
	[BokDatum] [datetime] NULL,
	[Konto] [int] NULL,
	[Spec] [varchar](10) NULL,
	[Belopp] [money] NULL,
	[Momskod] [smallint] NULL,
	[LopNr] [int] NULL,
	[tText] [varchar](30) NULL,
	[ProjektNr] [money] NULL,
	[Antal] [money] NULL,
	[FakturaNr] [varchar](20) NULL,
	[TypAvFaktura] [smallint] NULL,
	[id] [int] NOT NULL,
	[iPrefix] [smallint] NULL,
	[Dim1Nr] [int] NULL,
	[Dim2Nr] [int] NULL,
	[FinancialYearID] [smallint] NOT NULL,
	[BeloppUtl] [money] NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
