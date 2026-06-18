SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_JusteraProjektKalkyler_Kopia_UTV](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FileID] [int] NOT NULL,
	[FCProjectID] [int] NULL,
	[Kapitel] [nvarchar](max) NULL,
	[Kalkylpost] [nvarchar](10) NULL,
	[Identitet] [nvarchar](max) NULL,
	[Sorteringssiffra] [nvarchar](10) NULL,
	[ArtikelNr] [nvarchar](10) NULL,
	[Benämning] [nvarchar](max) NULL,
	[Mängd] [decimal](28, 8) NULL,
	[Enhet] [nvarchar](10) NULL,
	[Material] [decimal](28, 8) NULL,
	[Grossist] [nvarchar](10) NULL,
	[Tid] [decimal](28, 8) NULL,
	[UE] [decimal](28, 8) NULL,
	[Rabatt] [decimal](28, 8) NULL,
	[Spill] [decimal](28, 8) NULL,
	[Yrke] [nvarchar](10) NULL,
	[Konto] [nvarchar](5) NULL,
	[PE-Konto] [nvarchar](5) NULL,
	[P2-Konto] [nvarchar](5) NULL,
	[Vikt] [decimal](28, 8) NULL,
	[Viktklass] [nvarchar](5) NULL,
	[kg CO2e] [decimal](28, 8) NULL,
	[CO2klass] [nvarchar](10) NULL,
	[KopplatKontoID] [int] NOT NULL,
	[IncUpdate] [int] NOT NULL,
	[FCObjectRadID] [int] NOT NULL,
	[Summa] [decimal](28, 8) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_fact_JusteraProjektKalkyler_Kopia_UTV_IncUpdate] ON [dw].[fact_JusteraProjektKalkyler_Kopia_UTV]
(
	[IncUpdate] ASC
)
WHERE ([IncUpdate]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create trigger [CDC_fact_JusteraProjektKalkyler_Kopia_UTV_to_fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC] on dw.fact_JusteraProjektKalkyler_Kopia_UTV for 
	insert, update, delete as
begin
	set nocount on
	/*
	--
	-- Disbale trigger in current session
	--
	EXEC sys.sp_set_session_context 
		@key = N'Disable:fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC', 
		@value = 1; -- 1 = Disable; NULL/0 = Enabled
	*/
	if SESSION_CONTEXT(N'Disable:fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC') = 1
		return;
	
	
	
	insert into dw.fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC
	(
		[ID]
		,[FileID]
		,[FCProjectID]
		,[Kapitel]
		,[Kalkylpost]
		,[Identitet]
		,[Sorteringssiffra]
		,[ArtikelNr]
		,[Benämning]
		,[Mängd]
		,[Enhet]
		,[Material]
		,[Grossist]
		,[Tid]
		,[UE]
		,[Rabatt]
		,[Spill]
		,[Yrke]
		,[Konto]
		,[PE-Konto]
		,[P2-Konto]
		,[Vikt]
		,[Viktklass]
		,[kg CO2e]
		,[CO2klass]
		,[KopplatKontoID]
		,[IncUpdate]
		,[FCObjectRadID]
		,[Summa]
	)
	--
	-- Turn deleted/updated rows
	--
	select
		[ID] = f.[ID]
		,[FileID] = f.[FileID]
		,[FCProjectID] = f.[FCProjectID]
		,[Kapitel] = f.[Kapitel]
		,[Kalkylpost] = f.[Kalkylpost]
		,[Identitet] = f.[Identitet]
		,[Sorteringssiffra] = f.[Sorteringssiffra]
		,[ArtikelNr] = f.[ArtikelNr]
		,[Benämning] = f.[Benämning]
		,[Mängd] = -f.[Mängd]
		,[Enhet] = f.[Enhet]
		,[Material] = -f.[Material]
		,[Grossist] = f.[Grossist]
		,[Tid] = -f.[Tid]
		,[UE] = -f.[UE]
		,[Rabatt] = -f.[Rabatt]
		,[Spill] = -f.[Spill]
		,[Yrke] = f.[Yrke]
		,[Konto] = f.[Konto]
		,[PE-Konto] = f.[PE-Konto]
		,[P2-Konto] = f.[P2-Konto]
		,[Vikt] = -f.[Vikt]
		,[Viktklass] = f.[Viktklass]
		,[kg CO2e] = -f.[kg CO2e]
		,[CO2klass] = f.[CO2klass]
		,[KopplatKontoID] = f.[KopplatKontoID]
		,[IncUpdate] = f.[IncUpdate]
		,[FCObjectRadID] = f.[FCObjectRadID]
		,[Summa] = -f.[Summa]
	from
		deleted f			
	union all
	--
	-- Add new value for inserted/updated rows
	--
	select
		[ID] = f.[ID]
		,[FileID] = f.[FileID]
		,[FCProjectID] = f.[FCProjectID]
		,[Kapitel] = f.[Kapitel]
		,[Kalkylpost] = f.[Kalkylpost]
		,[Identitet] = f.[Identitet]
		,[Sorteringssiffra] = f.[Sorteringssiffra]
		,[ArtikelNr] = f.[ArtikelNr]
		,[Benämning] = f.[Benämning]
		,[Mängd] = f.[Mängd]
		,[Enhet] = f.[Enhet]
		,[Material] = f.[Material]
		,[Grossist] = f.[Grossist]
		,[Tid] = f.[Tid]
		,[UE] = f.[UE]
		,[Rabatt] = f.[Rabatt]
		,[Spill] = f.[Spill]
		,[Yrke] = f.[Yrke]
		,[Konto] = f.[Konto]
		,[PE-Konto] = f.[PE-Konto]
		,[P2-Konto] = f.[P2-Konto]
		,[Vikt] = f.[Vikt]
		,[Viktklass] = f.[Viktklass]
		,[kg CO2e] = f.[kg CO2e]
		,[CO2klass] = f.[CO2klass]
		,[KopplatKontoID] = f.[KopplatKontoID]
		,[IncUpdate] = f.[IncUpdate]
		,[FCObjectRadID] = f.[FCObjectRadID]
		,[Summa] = f.[Summa]
	from
		inserted f		
	
end
GO
ALTER TABLE [dw].[fact_JusteraProjektKalkyler_Kopia_UTV] ENABLE TRIGGER [CDC_fact_JusteraProjektKalkyler_Kopia_UTV_to_fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC]
GO
