SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger](
	[RSBelopp_0] [float] NULL,
	[RSKlar_1] [bit] NULL,
	[FCProjectID_2] [int] NULL,
	[FCVersionID_3] [int] NULL,
	[ResultatsammanställningID_4] [int] NULL,
	[MS_AUDIT_TIME_5] [datetime] NULL,
	[MS_AUDIT_USER_6] [nvarchar](255) NULL
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE TRIGGER [dbo].[TriggerInsert_WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger]
	ON [dbo].[WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger]
	AFTER INSERT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

INSERT INTO [dw].[fact_Projekt_Resultatsammanställning]
           ([FCProjectID]
           ,[FCVersionID]
           ,[RSBelopp]
           ,[RSKlar]
           ,[ResultatsammanställningID]
           ,[AuditUser]
           ,[AuditTime]
           ,[ExistsInWriteTable]
           ,[IncUpdate]
           ,[RowTypeID])
     select
		    [FCProjectID] = w.FCProjectID_2
           ,[FCVersionID] = w.FCVersionID_3
           ,[RSBelopp] = w.RSBelopp_0
           ,[RSKlar] = w.RSKlar_1
           ,[ResultatsammanställningID] = w.ResultatsammanställningID_4
           ,[AuditUser] = w.MS_AUDIT_USER_6
           ,[AuditTime] = w.MS_AUDIT_TIME_5
           ,[ExistsInWriteTable] = 1
           ,[IncUpdate] = 1
           ,[RowTypeID]	= 601
	  FROM
		INSERTED w
		--[dbo].[WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger] w
END

GO
ALTER TABLE [dbo].[WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger] ENABLE TRIGGER [TriggerInsert_WriteTable_fact_Projekt_Resultatsammanställning_WithTrigger]
GO
