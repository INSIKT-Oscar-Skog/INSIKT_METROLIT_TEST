SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[LyftBelopp] [decimal](28, 8) NULL,
	[InnehålletBelopp] [decimal](28, 8) NULL,
	[FaktureratBelopp] [decimal](28, 8) NULL,
	[ÅterståendeBelopp] [decimal](28, 8) NULL,
	[Kontraktsumma] [decimal](28, 8) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [int] NULL
) ON [PRIMARY]

GO
