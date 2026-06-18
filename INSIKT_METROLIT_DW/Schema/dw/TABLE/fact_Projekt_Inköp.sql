CREATE TABLE [dw].[fact_Projekt_Inköp](	 [FCProjectID] INT NOT NULL	,[FCVersionID] INT NOT NULL	,[KontoID] INT NOT NULL	,[InköpsprisBelopp] DECIMAL(18,6) NULL	,[InköpsvinstBelopp] DECIMAL(18,6) NULL	, CONSTRAINT [PK_fact_Projekt_Inköp] PRIMARY KEY CLUSTERED([FCProjectID] ASC, [FCVersionID] ASC, [KontoID] ASC))GOcreate trigger [CDC_fact_Projekt_Inköp_to_fact_Projekt_Inköp_FactCDC] on dw.fact_Projekt_Inköp for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Inköp_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Inköp_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Inköp_FactCDC]
	(
		[FCProjectID]
		,[FCVersionID]
		,[KontoID]
		,[InköpsprisBelopp]
		,[InköpsvinstBelopp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[KontoID] = f.[KontoID]
		,[InköpsprisBelopp] = -f.[InköpsprisBelopp]
		,[InköpsvinstBelopp] = -f.[InköpsvinstBelopp]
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
		,[InköpsprisBelopp] = f.[InköpsprisBelopp]
		,[InköpsvinstBelopp] = f.[InköpsvinstBelopp]
	from
		inserted f		
	
endGO
