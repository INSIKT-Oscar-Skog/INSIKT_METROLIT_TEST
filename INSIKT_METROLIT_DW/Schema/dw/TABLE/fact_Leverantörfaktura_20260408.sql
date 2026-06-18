SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Leverantörfaktura_20260408](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[LeverantörfakturaID] [int] NOT NULL,
	[FakturastatusID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[DateID] [int] NOT NULL,
	[Nettosumma] [numeric](28, 8) NULL,
	[Löpnummer] [bigint] NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
