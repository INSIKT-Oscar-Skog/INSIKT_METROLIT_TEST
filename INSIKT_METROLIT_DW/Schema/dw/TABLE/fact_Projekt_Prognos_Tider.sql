SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Prognos_Tider](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[Referensnyckel] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[TBelopp] [numeric](38, 8) NULL,
 CONSTRAINT [PK_fact_Projekt_Tider] PRIMARY KEY CLUSTERED 
(
	[FCProjectID] ASC,
	[FCVersionID] ASC,
	[Referensnyckel] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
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
