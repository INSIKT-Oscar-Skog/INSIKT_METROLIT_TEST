CREATE TABLE [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis](	 [ID] INT NOT NULL IDENTITY(1,1)	,[FCProjectID] INT NOT NULL	,[LyftBelopp] DECIMAL(28,8) NULL	,[InnehålletBelopp] DECIMAL(28,8) NULL	,[FaktureratBelopp] DECIMAL(28,8) NULL	,[ÅterståendeBelopp] DECIMAL(28,8) NULL	,[Kontraktsumma] DECIMAL(28,8) NULL	,[AuditUser] NVARCHAR(255) COLLATE Finnish_Swedish_CI_AS NULL	,[AuditTime] DATETIME NULL	,[RowTypeID] INT NULL	, CONSTRAINT [PK_fact_Projekt_Betalplan_Tidsbunden_Analysis] PRIMARY KEY CLUSTERED([FCProjectID] ASC))GOcreate trigger [CDC_fact_Projekt_Betalplan_Tidsbunden_Analysis_to_fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC] on [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC]
	(
		[ID]
		,[FCProjectID]
		,[LyftBelopp]
		,[InnehålletBelopp]
		,[FaktureratBelopp]
		,[ÅterståendeBelopp]
		,[Kontraktsumma]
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
		,[LyftBelopp] = -f.[LyftBelopp]
		,[InnehålletBelopp] = -f.[InnehålletBelopp]
		,[FaktureratBelopp] = -f.[FaktureratBelopp]
		,[ÅterståendeBelopp] = -f.[ÅterståendeBelopp]
		,[Kontraktsumma] = -f.[Kontraktsumma]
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
		,[LyftBelopp] = f.[LyftBelopp]
		,[InnehålletBelopp] = f.[InnehålletBelopp]
		,[FaktureratBelopp] = f.[FaktureratBelopp]
		,[ÅterståendeBelopp] = f.[ÅterståendeBelopp]
		,[Kontraktsumma] = f.[Kontraktsumma]
		,[AuditUser] = f.[AuditUser]
		,[AuditTime] = f.[AuditTime]
		,[RowTypeID] = f.[RowTypeID]
	from
		inserted f		
	
endGO
