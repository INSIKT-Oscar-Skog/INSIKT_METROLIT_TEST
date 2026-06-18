SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WriteTable_fact_Projekt_Planning_WithTrigger](
	[Kalkyl_0] [float] NULL,
	[Klar_1] [int] NULL,
	[FCProjectID_2] [int] NULL,
	[FCVersionID_3] [int] NULL,
	[KontoID_4] [int] NULL,
	[MS_AUDIT_TIME_5] [datetime] NULL,
	[MS_AUDIT_USER_6] [nvarchar](255) NULL
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TriggerInsert_WriteTable_fact_Projekt_Planning_WithTrigger]
	ON [dbo].[WriteTable_fact_Projekt_Planning_WithTrigger]
	AFTER INSERT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

INSERT INTO [dw].[fact_Projekt_Planning]
           ([FCProjectID]
           ,[FCVersionID]
           ,[KontoID]
           ,[Kalkyl]
           ,[Klar]
           ,[AuditUser]
           ,[AuditTime]
           ,[ExistsInWriteTable]
           ,[IncUpdate]
           ,[RowTypeID])
     select
		[FCProjectID] = w.FCProjectID_2
           ,[FCVersionID] = w.FCVersionID_3
           ,[KontoID] = w.KontoID_4
           ,[Kalkyl] = w.Kalkyl_0
           ,[Klar] = w.Klar_1
           ,[AuditUser] = w.MS_AUDIT_USER_6
           ,[AuditTime] = w.MS_AUDIT_TIME_5
           ,[ExistsInWriteTable] = 1
           ,[IncUpdate] = 1
           ,[RowTypeID]	= 210
	  FROM
		INSERTED w
		--[dbo].[WriteTable_fact_Projekt_Planning_WithTrigger] w
END

GO
ALTER TABLE [dbo].[WriteTable_fact_Projekt_Planning_WithTrigger] ENABLE TRIGGER [TriggerInsert_WriteTable_fact_Projekt_Planning_WithTrigger]
GO
