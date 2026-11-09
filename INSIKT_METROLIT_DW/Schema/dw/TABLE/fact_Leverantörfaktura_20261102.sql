SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Leverantörfaktura_20261102](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[LeverantörfakturaID] [int] NOT NULL,
	[FakturastatusID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[Fakturadatum] [int] NULL,
	[Förfallodatum] [int] NULL,
	[Nettosumma] [numeric](28, 8) NULL,
	[Fakturanummer] [bigint] NULL,
	[Löpnummer] [bigint] NULL,
	[VOUCHER_NO] [nvarchar](10) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
