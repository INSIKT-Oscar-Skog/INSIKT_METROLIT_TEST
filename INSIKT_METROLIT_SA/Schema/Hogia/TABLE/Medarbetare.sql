SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [Hogia].[Medarbetare](
	[MedarbNr] [decimal](18, 0) NULL,
	[Signatur] [varchar](3) NULL,
	[Namn] [varchar](30) NULL,
	[PAdress1] [varchar](30) NULL,
	[PAdress2] [varchar](30) NULL,
	[PAdress3] [varchar](30) NULL,
	[PAdress4] [varchar](30) NULL,
	[PPostNr] [varchar](30) NULL,
	[PAdress5] [varchar](30) NULL,
	[PAdress6] [varchar](30) NULL,
	[Telefon] [varchar](64) NULL,
	[Befattning] [varchar](30) NULL,
	[Saljare] [smallint] NOT NULL,
	[Sjalvkostnad] [money] NULL,
	[PrislistaUppdragsart] [smallint] NULL,
	[Pris1] [money] NULL,
	[Pris2] [money] NULL,
	[Pris3] [money] NULL,
	[Pris4] [money] NULL,
	[Pris5] [money] NULL,
	[Pris6] [money] NULL,
	[Pris7] [money] NULL,
	[Pris8] [money] NULL,
	[Pris9] [money] NULL,
	[Pris10] [money] NULL,
	[Kommentar] [int] NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
	[Dim1Nr] [int] NULL,
	[Dim2Nr] [int] NULL,
	[Email] [varchar](60) NULL,
	[EmploymentNo] [varchar](15) NULL,
	[OvertimePercent1] [money] NULL,
	[OvertimePercent2] [money] NULL,
	[Changed] [bit] NOT NULL,
	[SalaryTypeCategoryID] [int] NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
