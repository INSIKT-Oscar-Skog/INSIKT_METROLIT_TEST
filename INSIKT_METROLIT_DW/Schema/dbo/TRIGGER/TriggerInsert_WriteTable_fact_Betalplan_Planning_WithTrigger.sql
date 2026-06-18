SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TriggerInsert_WriteTable_fact_Betalplan_Planning_WithTrigger]
    ON [dbo].[WriteTable_Fact_Betalplan_Planning_WithTrigger]
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dw].[fact_Projekt_Betalplan_Planning]
        (
        [FCProjectID]
        ,[FCVersionID]
        ,[BetalplanRadID]
        ,[MonthID]
        ,[PlanningAmount]
        ,[AuditUser]
        ,[AuditTime]
        ,[ExistsInWriteTable]
        ,[IncUpdate]
        ,[RowTypeID]
        )
    SELECT
        [FCProjectID] = [w].[FCProjectID_1]
        ,[FCVersionID] = [w].[FCVersionID_2]
        ,[BetalplanRadID] = [w].[BetalplanRadID_3]
        ,[MonthID] = [w].[FiscalPeriodID_4]
        ,[PlanningAmount] = [w].[PlanningAmount_0]
        ,[AuditUser] = w.[MS_AUDIT_USER_6]
        ,[AuditTime] = w.[MS_AUDIT_TIME_5]
        ,[ExistsInWriteTable] = 1
        ,[IncUpdate] = 1
        ,[RowTypeID] = 201 -- ProjektPlanerinring - Betalplan
    FROM
    INSERTED w
    --[dbo].[WriteTable_fact_Betalplan_Planning_WithTrigger] w
END

GO
ALTER TABLE [dbo].[WriteTable_Fact_Betalplan_Planning_WithTrigger] ENABLE TRIGGER [TriggerInsert_WriteTable_fact_Betalplan_Planning_WithTrigger]
GO
