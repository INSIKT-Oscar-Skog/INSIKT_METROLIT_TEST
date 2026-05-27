CREATE TABLE [dw].[fact_Projekt_Budget](	 [FCProjectID] INT NOT NULL	,[FCVersionID] INT NOT NULL	,[KontoID] INT NOT NULL	,[Belopp] DECIMAL(18,8) NULL	, CONSTRAINT [PK_fact_Projekt_Budget_1] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [FCVersionID] ASC, [KontoID] ASC))GOcreate trigger [CDC_fact_Projekt_Budget_to_fact_Projekt_Budget_FactCDC] on [dw].[fact_Projekt_Budget] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Budget_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Budget_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Budget_FactCDC]
	(
		[FCProjectID]
		,[FCVersionID]
		,[KontoID]
		,[Belopp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[KontoID] = f.[KontoID]
		,[Belopp] = -f.[Belopp]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[KontoID] = f.[KontoID]
		,[Belopp] = f.[Belopp]
	from
		inserted f		
	
endGO
