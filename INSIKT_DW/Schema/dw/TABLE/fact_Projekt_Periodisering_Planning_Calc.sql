CREATE TABLE [dw].[fact_Projekt_Periodisering_Planning_Calc](	 [ID] INT NOT NULL IDENTITY(1,1)	,[FCProjectID] INT NOT NULL	,[FCVersionID] INT NOT NULL	,[MonthID] INT NOT NULL	,[KontoID] INT NOT NULL CONSTRAINT [DF_fact_Projekt_Periodisering_Planning_Calc_AktivitetID] DEFAULT((-5))	,[BeräknatPeriodiseratBelopp] DECIMAL(28,8) NULL	, CONSTRAINT [PK__fact_Projekt_Periodisering_Planning_Calc] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [FCVersionID] ASC, [MonthID] ASC, [KontoID] ASC))GOcreate trigger [CDC_fact_Projekt_Periodisering_Planning_Calc_to_fact_Projekt_Periodisering_Planning_Calc_FactCDC] on [dw].[fact_Projekt_Periodisering_Planning_Calc] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Periodisering_Planning_Calc_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Periodisering_Planning_Calc_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Periodisering_Planning_Calc_FactCDC]
	(
		[ID]
		,[FCProjectID]
		,[FCVersionID]
		,[MonthID]
		,[KontoID]
		,[BeräknatPeriodiseratBelopp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[ID] = f.[ID]
		,[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[MonthID] = f.[MonthID]
		,[KontoID] = f.[KontoID]
		,[BeräknatPeriodiseratBelopp] = -f.[BeräknatPeriodiseratBelopp]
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
		,[MonthID] = f.[MonthID]
		,[KontoID] = f.[KontoID]
		,[BeräknatPeriodiseratBelopp] = f.[BeräknatPeriodiseratBelopp]
	from
		inserted f		
	
endGO
