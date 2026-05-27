CREATE TABLE [dw].[fact_Projekt_Utilities](	 [FCProjectID] INT NOT NULL	,[FCVersionID] INT NOT NULL	,[FCProjectStartMonthID] DECIMAL(18,0) NULL	,[FCProjectStartWritabilityMonthID] DECIMAL(18,0) NULL	,[FCProjectEndMonthID] DECIMAL(18,0) NULL	,[LastUtfallMonthID] DECIMAL(18,0) NULL	, CONSTRAINT [PK__fact_Pro__D05DC09F6C114A8C] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [FCVersionID] ASC))GOcreate trigger [CDC_fact_Projekt_Utilities_to_fact_Projekt_Utilities_FactCDC] on dw.fact_Projekt_Utilities for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Utilities_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Utilities_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Utilities_FactCDC]
	(
		[FCProjectID]
		,[FCVersionID]
		,[FCProjectStartMonthID]
		,[FCProjectStartWritabilityMonthID]
		,[FCProjectEndMonthID]
		,[LastUtfallMonthID]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[FCProjectStartMonthID] = -f.[FCProjectStartMonthID]
		,[FCProjectStartWritabilityMonthID] = -f.[FCProjectStartWritabilityMonthID]
		,[FCProjectEndMonthID] = -f.[FCProjectEndMonthID]
		,[LastUtfallMonthID] = -f.[LastUtfallMonthID]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[FCProjectStartMonthID] = f.[FCProjectStartMonthID]
		,[FCProjectStartWritabilityMonthID] = f.[FCProjectStartWritabilityMonthID]
		,[FCProjectEndMonthID] = f.[FCProjectEndMonthID]
		,[LastUtfallMonthID] = f.[LastUtfallMonthID]
	from
		inserted f		
	
endGO
