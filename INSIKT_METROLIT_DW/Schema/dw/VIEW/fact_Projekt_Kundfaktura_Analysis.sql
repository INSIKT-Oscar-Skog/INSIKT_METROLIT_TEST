SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create VIEW [dw].[fact_Projekt_Kundfaktura_Analysis] AS

-- Underprojektens egna rader
SELECT
    [FCProjectID]      = fcp.FCProjectID
    ,[KundID]          = f.KundID
    ,[KundfakturaID]   = f.KundfakturaID
    ,[FakturastatusID] = f.FakturastatusID
    ,[DateID]          = f.DateID
    ,[Nettosumma]      = f.Nettosumma
    ,[Fakturanummer]   = f.Fakturanummer
    ,[Löpnummer]       = f.Löpnummer
FROM [dw].[fact_Kundfaktura] f
    INNER JOIN dw.base_FCProject fcp ON 
        fcp.ProjektID = f.ProjektID

UNION ALL

-- Samma fakturor, men lagda på huvudprojektet
SELECT
    [FCProjectID]      = fcp.HuvudFCProjectID
    ,[KundID]          = f.KundID
    ,[KundfakturaID]   = f.KundfakturaID
    ,[FakturastatusID] = f.FakturastatusID
    ,[DateID]          = f.DateID
    ,[Nettosumma]      = f.Nettosumma
    ,[Fakturanummer]   = f.Fakturanummer
    ,[Löpnummer]       = f.Löpnummer
FROM [dw].[fact_Kundfaktura] f
    INNER JOIN dw.base_FCProject fcp ON 
        fcp.ProjektID = f.ProjektID
WHERE fcp.HuvudFCProjectID IS NOT NULL;
GO
