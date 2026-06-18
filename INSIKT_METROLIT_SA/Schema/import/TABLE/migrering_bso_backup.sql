SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [import].[migrering_bso_backup](
	[Projektnummer] [nvarchar](50) NULL,
	[Kontonummer] [nvarchar](10) NULL,
	[Produktionsbudget] [decimal](28, 8) NULL,
	[ÄTA] [decimal](28, 8) NULL,
	[Inköp] [decimal](28, 8) NULL,
	[BÅK] [decimal](28, 8) NULL,
	[Kommentar] [nvarchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
