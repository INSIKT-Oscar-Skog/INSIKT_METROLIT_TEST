SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Tidrapport](
	[AffärsområdeID] [int] NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[MonthID] [int] NOT NULL,
	[AnställdID] [int] NOT NULL,
	[Timmar] [decimal](28, 8) NULL,
 CONSTRAINT [PK_fact_Projekt_Tidrapport_1] PRIMARY KEY CLUSTERED 
(
	[AffärsområdeID] ASC,
	[FCProjectID] ASC,
	[ProjektID] ASC,
	[MonthID] ASC,
	[AnställdID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Tidrapport_to_fact_Projekt_Tidrapport_FactCDC] on [dw].[fact_Projekt_Tidrapport] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Tidrapport_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Tidrapport_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Tidrapport_FactCDC]
	(
		[AffärsområdeID]
		,[FCProjectID]
		,[ProjektID]
		,[MonthID]
		,[AnställdID]
		,[Timmar]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[AffärsområdeID] = f.[AffärsområdeID]
		,[FCProjectID] = f.[FCProjectID]
		,[ProjektID] = f.[ProjektID]
		,[MonthID] = f.[MonthID]
		,[AnställdID] = f.[AnställdID]
		,[Timmar] = -f.[Timmar]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[AffärsområdeID] = f.[AffärsområdeID]
		,[FCProjectID] = f.[FCProjectID]
		,[ProjektID] = f.[ProjektID]
		,[MonthID] = f.[MonthID]
		,[AnställdID] = f.[AnställdID]
		,[Timmar] = f.[Timmar]
	from
		inserted f		
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Tidrapport] ENABLE TRIGGER [CDC_fact_Projekt_Tidrapport_to_fact_Projekt_Tidrapport_FactCDC]
GO
