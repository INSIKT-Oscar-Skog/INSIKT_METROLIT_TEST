SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Inköp](
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[InköpsprisBelopp] [decimal](18, 6) NULL,
	[InköpsvinstBelopp] [decimal](18, 6) NULL,
 CONSTRAINT [PK_fact_Projekt_Inköp] PRIMARY KEY CLUSTERED 
(
	[FCProjectID] ASC,
	[FCVersionID] ASC,
	[KontoID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Inköp_to_fact_Projekt_Inköp_FactCDC] on dw.fact_Projekt_Inköp for 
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
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Inköp] ENABLE TRIGGER [CDC_fact_Projekt_Inköp_to_fact_Projekt_Inköp_FactCDC]
GO
