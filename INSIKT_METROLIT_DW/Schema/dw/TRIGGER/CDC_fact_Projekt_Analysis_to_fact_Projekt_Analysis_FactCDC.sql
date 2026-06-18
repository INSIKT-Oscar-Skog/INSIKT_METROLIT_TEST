SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Analysis_to_fact_Projekt_Analysis_FactCDC] on dw.fact_Projekt_Analysis for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Analysis_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Analysis_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Analysis_FactCDC]
	(
		[FCProjectID]
		,[KontoID]
		,[AktuellPrognos]
		,[PrevPrognos]
		,[AktuellÄta]
		,[PrevÄta]
		,[AktuellBudget]
		,[PrevBudget]
		,[AktuellInköp]
		,[PrevInköp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[KontoID] = f.[KontoID]
		,[AktuellPrognos] = -f.[AktuellPrognos]
		,[PrevPrognos] = -f.[PrevPrognos]
		,[AktuellÄta] = -f.[AktuellÄta]
		,[PrevÄta] = -f.[PrevÄta]
		,[AktuellBudget] = -f.[AktuellBudget]
		,[PrevBudget] = -f.[PrevBudget]
		,[AktuellInköp] = -f.[AktuellInköp]
		,[PrevInköp] = -f.[PrevInköp]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[KontoID] = f.[KontoID]
		,[AktuellPrognos] = f.[AktuellPrognos]
		,[PrevPrognos] = f.[PrevPrognos]
		,[AktuellÄta] = f.[AktuellÄta]
		,[PrevÄta] = f.[PrevÄta]
		,[AktuellBudget] = f.[AktuellBudget]
		,[PrevBudget] = f.[PrevBudget]
		,[AktuellInköp] = f.[AktuellInköp]
		,[PrevInköp] = f.[PrevInköp]
	from
		inserted f		
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Analysis] ENABLE TRIGGER [CDC_fact_Projekt_Analysis_to_fact_Projekt_Analysis_FactCDC]
GO
