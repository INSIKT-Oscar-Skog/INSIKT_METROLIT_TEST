SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Resultat_Planning_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[PlanningVersionID] [int] NOT NULL,
	[PostingDateID] [int] NOT NULL,
	[BolagID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[Organisation_LeafID] [int] NOT NULL,
	[PlanningAmount] [numeric](28, 8) NULL,
	[PlanningQuantity] [numeric](28, 8) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[ExistsInWriteTable] [bit] NOT NULL,
	[IncUpdate] [bit] NOT NULL,
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
