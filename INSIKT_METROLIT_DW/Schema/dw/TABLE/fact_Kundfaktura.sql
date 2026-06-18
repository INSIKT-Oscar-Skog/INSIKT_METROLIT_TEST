SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Kundfaktura](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[KundID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[KundfakturaID] [int] NOT NULL,
	[FakturastatusID] [int] NOT NULL,
	[DateID] [int] NOT NULL,
	[Nettosumma] [numeric](28, 8) NULL,
	[Fakturanummer] [bigint] NULL,
	[Löpnummer] [bigint] NULL,
	[INSIKT_Internt_Fakturanummer] [nvarchar](100) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [smallint] NOT NULL,
 CONSTRAINT [PK_fact_Kundfaktura] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
