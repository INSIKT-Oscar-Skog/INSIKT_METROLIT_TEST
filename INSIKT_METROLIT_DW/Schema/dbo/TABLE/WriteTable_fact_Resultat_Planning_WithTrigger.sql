SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WriteTable_fact_Resultat_Planning_WithTrigger](
	[PlanningAmount_0] [float] NULL,
	[PlanningQuantity_1] [float] NULL,
	[KontoID_2] [int] NULL,
	[PlanningVersionID_3] [int] NULL,
	[DateID_4] [int] NULL,
	[Organisation_LeafID_5] [int] NULL,
	[BolagID_6] [int] NULL,
	[MS_AUDIT_TIME_7] [datetime] NULL,
	[MS_AUDIT_USER_8] [nvarchar](255) NULL
) ON [PRIMARY]

GO
