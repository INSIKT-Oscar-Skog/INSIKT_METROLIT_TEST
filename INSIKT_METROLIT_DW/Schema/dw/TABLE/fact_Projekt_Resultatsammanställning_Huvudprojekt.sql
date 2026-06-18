SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[ResultatsammanställningID] [int] NOT NULL,
	[RSBelopp] [numeric](38, 8) NULL,
 CONSTRAINT [PK_fact_Projekt_Resultatsammanställning_Huvudprojekt] PRIMARY KEY CLUSTERED 
(
	[FCProjectID] ASC,
	[FCVersionID] ASC,
	[ResultatsammanställningID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Resultatsammanställning_Huvudprojekt_to_fact_Projekt_Resultatsammanställning_Huvudprojekt_FactCDC] on [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt] for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_Projekt_Resultatsammanställning_Huvudprojekt_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_Projekt_Resultatsammanställning_Huvudprojekt_FactCDC') = 1
		return;
	
	
	
	insert into [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt_FactCDC]
	(
		[FCProjectID]
		,[FCVersionID]
		,[ResultatsammanställningID]
		,[RSBelopp]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[ResultatsammanställningID] = f.[ResultatsammanställningID]
		,[RSBelopp] = -f.[RSBelopp]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[ResultatsammanställningID] = f.[ResultatsammanställningID]
		,[RSBelopp] = f.[RSBelopp]
	from
		inserted f		
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt] ENABLE TRIGGER [CDC_fact_Projekt_Resultatsammanställning_Huvudprojekt_to_fact_Projekt_Resultatsammanställning_Huvudprojekt_FactCDC]
GO
