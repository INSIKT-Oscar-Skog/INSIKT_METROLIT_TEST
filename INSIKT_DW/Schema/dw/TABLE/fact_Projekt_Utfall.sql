CREATE TABLE [dw].[fact_Projekt_Utfall](	 [FCProjectID] INT NOT NULL	,[ProjektID] INT NOT NULL	,[MonthID] INT NOT NULL	,[KontoID] INT NOT NULL	,[Amount] NUMERIC NULL	, CONSTRAINT [PK_fact_Projekt_Utfall] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [ProjektID] ASC, [MonthID] ASC, [KontoID] ASC))GOcreate trigger [CDC_fact_Projekt_Utfall_to_fact_Projekt_Utfall_FactCDC] on [dw].[fact_Projekt_Utfall] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Utfall_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Utfall_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Utfall_FactCDC]
	(
		[FCProjectID]
		,[ProjektID]
		,[MonthID]
		,[KontoID]
		,[Amount]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[ProjektID] = f.[ProjektID]
		,[MonthID] = f.[MonthID]
		,[KontoID] = f.[KontoID]
		,[Amount] = -f.[Amount]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[ProjektID] = f.[ProjektID]
		,[MonthID] = f.[MonthID]
		,[KontoID] = f.[KontoID]
		,[Amount] = f.[Amount]
	from
		inserted f		
	
endGO
