SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_GeneralLedger_Unit4_UpdatedAt_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Unit4LastUpdatedAt] [datetime2](7) NOT NULL,
	[DwUpdatedAt] [datetime2](7) NOT NULL
) ON [PRIMARY]

GO
