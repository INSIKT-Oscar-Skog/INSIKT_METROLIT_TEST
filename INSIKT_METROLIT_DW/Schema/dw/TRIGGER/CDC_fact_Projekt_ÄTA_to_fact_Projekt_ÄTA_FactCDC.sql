SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_ÄTA_to_fact_Projekt_ÄTA_FactCDC] on dw.fact_Projekt_ÄTA for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_ÄTA_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_ÄTA_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_ÄTA_FactCDC]
	(
		[ID]
		,[FCProjectID]
		,[FCVersionID]
		,[KontoID]
		,[ÄTAStatusID]
		,[ÄTABelopp]
		,[AuditUser]
		,[AuditTime]
		,[RowTypeID]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[ID] = f.[ID]
		,[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[KontoID] = f.[KontoID]
		,[ÄTAStatusID] = f.[ÄTAStatusID]
		,[ÄTABelopp] = -f.[ÄTABelopp]
		,[AuditUser] = f.[AuditUser]
		,[AuditTime] = f.[AuditTime]
		,[RowTypeID] = f.[RowTypeID]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[ID] = f.[ID]
		,[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[KontoID] = f.[KontoID]
		,[ÄTAStatusID] = f.[ÄTAStatusID]
		,[ÄTABelopp] = f.[ÄTABelopp]
		,[AuditUser] = f.[AuditUser]
		,[AuditTime] = f.[AuditTime]
		,[RowTypeID] = f.[RowTypeID]
	from
		inserted f		
	
end
GO
ALTER TABLE [dw].[fact_Projekt_ÄTA] ENABLE TRIGGER [CDC_fact_Projekt_ÄTA_to_fact_Projekt_ÄTA_FactCDC]
GO
