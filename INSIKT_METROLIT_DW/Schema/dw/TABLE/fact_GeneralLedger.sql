SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_GeneralLedger](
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
	[VOUCHER_NO] [nvarchar](100) NULL,
	[ROW_NO] [nvarchar](100) NULL,
	[vertext] [nvarchar](150) NULL,
	[Löpnummer] [bigint] NULL,
	[Referensnummer] [nvarchar](100) NULL,
	[SourceRowVersion] [nvarchar](100) NULL,
	[AVV1] [nvarchar](100) NULL,
 CONSTRAINT [PK__fact_Gen__3214EC27C8B653AA] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[fact_GeneralLedger] ADD  CONSTRAINT [DF_fact_GeneralLedger_AffärsområdeID]  DEFAULT ((-24)) FOR [AffärsområdeID]
GO
