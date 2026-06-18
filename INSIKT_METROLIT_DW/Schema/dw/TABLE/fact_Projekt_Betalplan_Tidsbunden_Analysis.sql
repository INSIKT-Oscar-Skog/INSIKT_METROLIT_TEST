SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[LyftBelopp] [decimal](28, 8) NULL,
	[InnehålletBelopp] [decimal](28, 8) NULL,
	[FaktureratBelopp] [decimal](28, 8) NULL,
	[ÅterståendeBelopp] [decimal](28, 8) NULL,
	[Kontraktsumma] [decimal](28, 8) NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[RowTypeID] [int] NULL,
 CONSTRAINT [PK_fact_Projekt_Betalplan_Tidsbunden_Analysis] PRIMARY KEY CLUSTERED 
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_Projekt_Betalplan_Tidsbunden_Analysis_to_fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC] on [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis] for 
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
	
end
GO
ALTER TABLE [dw].[fact_Projekt_Betalplan_Tidsbunden_Analysis] ENABLE TRIGGER [CDC_fact_Projekt_Betalplan_Tidsbunden_Analysis_to_fact_Projekt_Betalplan_Tidsbunden_Analysis_FactCDC]
GO
