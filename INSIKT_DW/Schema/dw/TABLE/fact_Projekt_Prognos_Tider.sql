CREATE TABLE [dw].[fact_Projekt_Prognos_Tider](	 [FCProjectID] INT NOT NULL	,[FCVersionID] INT NOT NULL	,[Referensnyckel] INT NOT NULL	,[KontoID] INT NOT NULL	,[TBelopp] NUMERIC NULL	, CONSTRAINT [PK_fact_Projekt_Tider] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [FCVersionID] ASC, [Referensnyckel] ASC))GOcreate trigger [CDC_fact_Projekt_Prognos_Tider_to_fact_Projekt_Prognos_Tider_FactCDC] on [dw].[fact_Projekt_Prognos_Tider] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Prognos_Tider_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Prognos_Tider_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Prognos_Tider_FactCDC]
	(
		[FCProjectID]
		,[FCVersionID]
		,[Referensnyckel]
		,[KontoID]
		,[TBelopp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[Referensnyckel] = f.[Referensnyckel]
		,[KontoID] = f.[KontoID]
		,[TBelopp] = -f.[TBelopp]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[Referensnyckel] = f.[Referensnyckel]
		,[KontoID] = f.[KontoID]
		,[TBelopp] = f.[TBelopp]
	from
		inserted f		
	
endGO
