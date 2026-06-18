SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC](
	[CDC_ID] [int] IDENTITY(1,1) NOT NULL,
	[ID] [int] NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[LyftBelopp] [decimal](28, 8) NULL,
	[InnehålletBelopp] [decimal](28, 8) NULL,
	[FaktureratBelopp] [decimal](28, 8) NULL,
	[ÅterståendeBelopp] [decimal](28, 8) NULL,
	[Kontraktsumma] [decimal](28, 8) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[CDC_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
