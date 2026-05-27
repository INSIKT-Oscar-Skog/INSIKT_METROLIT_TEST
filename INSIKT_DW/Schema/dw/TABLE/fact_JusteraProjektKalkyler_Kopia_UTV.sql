CREATE TABLE [dw].[fact_JusteraProjektKalkyler_Kopia_UTV](	 [ID] INT NOT NULL IDENTITY(1,1)	,[FileID] INT NOT NULL	,[FCProjectID] INT NULL	,[Kapitel] NVARCHAR(MAX) COLLATE Finnish_Swedish_CI_AS NULL	,[Kalkylpost] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[Identitet] NVARCHAR(MAX) COLLATE Finnish_Swedish_CI_AS NULL	,[Sorteringssiffra] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[ArtikelNr] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[Benämning] NVARCHAR(MAX) COLLATE Finnish_Swedish_CI_AS NULL	,[Mängd] DECIMAL(28,8) NULL	,[Enhet] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[Material] DECIMAL(28,8) NULL	,[Grossist] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[Tid] DECIMAL(28,8) NULL	,[UE] DECIMAL(28,8) NULL	,[Rabatt] DECIMAL(28,8) NULL	,[Spill] DECIMAL(28,8) NULL	,[Yrke] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[Konto] NVARCHAR(5) COLLATE Finnish_Swedish_CI_AS NULL	,[PE-Konto] NVARCHAR(5) COLLATE Finnish_Swedish_CI_AS NULL	,[P2-Konto] NVARCHAR(5) COLLATE Finnish_Swedish_CI_AS NULL	,[Vikt] DECIMAL(28,8) NULL	,[Viktklass] NVARCHAR(5) COLLATE Finnish_Swedish_CI_AS NULL	,[kg CO2e] DECIMAL(28,8) NULL	,[CO2klass] NVARCHAR(10) COLLATE Finnish_Swedish_CI_AS NULL	,[KopplatKontoID] INT NOT NULL	,[IncUpdate] INT NOT NULL	,[FCObjectRadID] INT NOT NULL	,[Summa] DECIMAL(28,8) NULL)CREATE NONCLUSTERED INDEX [IX_fact_JusteraProjektKalkyler_Kopia_UTV_IncUpdate] ON [dw].[fact_JusteraProjektKalkyler_Kopia_UTV] ([IncUpdate] ASC)GOcreate trigger [CDC_fact_JusteraProjektKalkyler_Kopia_UTV_to_fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC] on dw.fact_JusteraProjektKalkyler_Kopia_UTV for 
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
	
endGO
