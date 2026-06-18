SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_GeneralLedger_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[PostingDateID] [int] NOT NULL,
	[BolagID] [int] NULL,
	[KontoID] [int] NOT NULL,
	[AffärsområdeID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[MotpartID] [int] NULL,
	[VerifikationstypID] [int] NULL,
	[GLTransactionTypeID] [int] NOT NULL,
	[Amount] [numeric](28, 8) NULL,
	[Number] [numeric](28, 8) NULL,
	[RowTypeID] [smallint] NOT NULL,
	[SA_SourceSystemID] [int] NOT NULL,
	[VOUCHER_NO] [nchar](100) NULL,
	[ROW_NO] [nchar](100) NULL,
	[vertext] [nvarchar](150) NULL,
	[Löpnummer] [bigint] NULL,
	[Referensnummer] [nchar](100) NULL,
	[SourceRowVersion] [nchar](100) NULL
) ON [PRIMARY]

GO
