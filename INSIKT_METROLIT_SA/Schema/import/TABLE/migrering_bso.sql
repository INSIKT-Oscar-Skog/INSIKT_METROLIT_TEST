SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [import].[migrering_bso](
	[Projektnummer] [int] NULL,
	[Kontonummer] [smallint] NULL,
	[Produktionsbudget] [float] NULL,
	[ÄTA] [nvarchar](1) NULL,
	[Inköp] [float] NULL,
	[BÅK] [nvarchar](1) NULL,
	[column7] [nvarchar](1) NULL
) ON [PRIMARY]

GO
