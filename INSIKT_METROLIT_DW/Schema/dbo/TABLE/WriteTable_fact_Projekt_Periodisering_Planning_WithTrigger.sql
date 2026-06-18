CREATE TABLE [dbo].[WriteTable_fact_Projekt_Periodisering_Planning_WithTrigger](	 [PeriodiseratBelopp_0] FLOAT NULL	,[FCProjectID_1] INT NULL	,[FCVersionID_2] INT NULL	,[FiscalPeriodID_3] INT NULL	,[KontoID_4] INT NULL	,[MS_AUDIT_TIME_5] DATETIME NULL	,[MS_AUDIT_USER_6] NVARCHAR(255) COLLATE Finnish_Swedish_CI_AS NULL)GO



create TRIGGER [dbo].[TriggerInsert_WriteTable_fact_Projekt_Periodisering_Planning_WithTrigger]
	ON [dbo].[WriteTable_fact_Projekt_Periodisering_Planning_WithTrigger]
	AFTER INSERT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

INSERT INTO [dw].[fact_Projekt_Periodisering_Planning]
           ([FCProjectID]
           ,[FCVersionID]
           ,[MonthID]
           ,[KontoID]
           ,[PeriodiseratBelopp]
           ,[AuditUser]
           ,[AuditTime]
           ,[ExistsInWriteTable]
           ,[IncUpdate]
           ,[IncUpdateAnalysis]
           ,[RowTypeID])
		   select
		   [FCProjectID] = w.FCProjectID_1
           ,[FCVersionID] = w.FCVersionID_2
           ,[MonthID]	  = w.FiscalPeriodID_3
           ,[KontoID]	  = w.KontoID_4
           ,[PeriodiseratBelopp] = w.PeriodiseratBelopp_0
           ,[AuditUser] = w.MS_AUDIT_USER_6
           ,[AuditTime] = w.MS_AUDIT_TIME_5
           ,[ExistsInWriteTable] = 1
           ,[IncUpdate] = 1
           ,[IncUpdateAnalysis] = 0
           ,[RowTypeID] = 220
	  FROM
		INSERTED w
		--[dbo].[WriteTable_fact_Projekt_Periodisering_Planning_WithTrigger] w
ENDGO
