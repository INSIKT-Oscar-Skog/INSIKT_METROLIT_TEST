SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Prognos_Tider_to_fact_Projekt_Prognos_Tider_FactCDC] on [dw].[fact_Projekt_Prognos_Tider] for 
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
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Prognos_Tider] ENABLE TRIGGER [CDC_fact_Projekt_Prognos_Tider_to_fact_Projekt_Prognos_Tider_FactCDC]
GO
