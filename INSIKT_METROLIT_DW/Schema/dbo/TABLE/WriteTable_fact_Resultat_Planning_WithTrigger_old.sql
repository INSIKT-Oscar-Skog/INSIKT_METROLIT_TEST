SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WriteTable_fact_Resultat_Planning_WithTrigger_old](
	[PlanningAmount_0] [float] NULL,
	[PlanningQuantity_1] [float] NULL,
	[KontoID_2] [int] NULL,
	[PlanningVersionID_3] [int] NULL,
	[DateID_4] [int] NULL,
	[Organisation_LeafID_5] [int] NULL,
	[MS_AUDIT_TIME_6] [datetime] NULL,
	[MS_AUDIT_USER_7] [nvarchar](255) NULL
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create TRIGGER [dbo].[TriggerInsert_WriteTable_fact_Resultat_Planning_WithTrigger]
	ON [dbo].[WriteTable_fact_Resultat_Planning_WithTrigger_old]
	AFTER INSERT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	INSERT INTO [dw].[fact_Resultat_Planning]
	(
		[PlanningVersionID]
		,[PostingDateID]
		,[KontoID]
		,[Organisation_LeafID]

		,[BolagID]
		,[PlanningAmount]
		,[PlanningQuantity]
		
		,[AuditUser]
		,[AuditTime]
		
		,[ExistsInWriteTable]
		,[IncUpdate]
		,[RowTypeID]
	)
	SELECT 
		[PlanningVersionID] = w.[PlanningVersionID_3]
		,[PostingDateID] = w.[DateID_4]
		,[KontoID] = w.[KontoID_2]
		,[Organisation_LeafID] = w.[Organisation_LeafID_5]

		,[BolagID] = isnull([dimOrganisation].[ToBolagID], -15)
		,[PlanningAmount] = w.[PlanningAmount_0]
		,[PlanningQuantity] = w.[PlanningQuantity_1]
		
		,[AuditUser] = w.[MS_AUDIT_USER_7]
		,[AuditTime] = w.[MS_AUDIT_TIME_6]

		,[ExistsInWriteTable] = 1
		,[IncUpdate] = 1
		,[RowTypeID] = 101
	FROM
		INSERTED w
		-- [dbo].[WriteTable_fact_Resultat_Planning_WithTrigger] w
			left join [dw].[dim_Organisation_PlanningMap] [dimOrganisation] on
				[dimOrganisation].[Organisation_LeafID] =  w.[Organisation_LeafID_5]
END

GO
ALTER TABLE [dbo].[WriteTable_fact_Resultat_Planning_WithTrigger_old] ENABLE TRIGGER [TriggerInsert_WriteTable_fact_Resultat_Planning_WithTrigger]
GO
