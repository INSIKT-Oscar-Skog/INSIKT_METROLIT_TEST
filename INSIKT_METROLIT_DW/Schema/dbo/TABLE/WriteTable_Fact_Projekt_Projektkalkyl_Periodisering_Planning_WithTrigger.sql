SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger](
	[Periodiseringsmetod_0] [int] NULL,
	[Startdatum_1] [int] NULL,
	[Slutdatum_2] [int] NULL,
	[FCProjectID_3] [int] NULL,
	[FCVersionID_4] [int] NULL,
	[KontoID_5] [int] NULL,
	[MS_AUDIT_TIME_6] [datetime] NULL,
	[MS_AUDIT_USER_7] [nvarchar](255) NULL
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE TRIGGER [dbo].[TriggerInsert_WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger]
	ON [dbo].[WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger]
	AFTER INSERT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


INSERT INTO [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning]
           ([FCProjectID]
           ,[FCVersionID]
           ,[KontoID]
           ,[Periodiseringsmetod]
           ,[Startdatum]
           ,[Slutdatum]
           ,[AuditUser]
           ,[AuditTime]
           ,[ExistsInWriteTable]
           ,[IncUpdate]
           ,[RowTypeID])
	select
			[FCProjectID] = w.FCProjectID_3
           ,[FCVersionID] = w.FCVersionID_4
           ,[KontoID]	  = w.KontoID_5
           ,[Periodiseringsmetod] = w.Periodiseringsmetod_0
           ,[Startdatum]  = w.Startdatum_1
           ,[Slutdatum]	  = w.Slutdatum_2
           ,[AuditUser]	  = w.MS_AUDIT_USER_7
           ,[AuditTime]	  = w.MS_AUDIT_TIME_6
           ,[ExistsInWriteTable] = 1
           ,[IncUpdate] = 1
           ,[RowTypeID] = 250
	FROM
		INSERTED w
		--[dbo].[WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger] w
END


GO
ALTER TABLE [dbo].[WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger] ENABLE TRIGGER [TriggerInsert_WriteTable_Fact_Projekt_Projektkalkyl_Periodisering_Planning_WithTrigger]
GO
