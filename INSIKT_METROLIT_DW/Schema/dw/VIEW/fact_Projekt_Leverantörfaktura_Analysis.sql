SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create VIEW [dw].[fact_Projekt_Leverantörfaktura_Analysis] AS

-- Underprojektens egna rader (som din nuvarande vy)
SELECT
    [FCProjectID]          = fcp.FCProjectID
    ,[LeverantörID]        = f.LeverantörID
    ,[LeverantörfakturaID] = f.LeverantörfakturaID
    ,[FakturastatusID]     = f.FakturastatusID
    ,[DateID]              = f.DateID
    ,[Nettosumma]          = f.Nettosumma
    ,[Fakturanummer]       = f.Fakturanummer
    ,[Löpnummer]           = f.Löpnummer
FROM [dw].[fact_Leverantörfaktura] f
    INNER JOIN dw.base_FCProject fcp ON 
        fcp.ProjektID = f.ProjektID

UNION ALL

-- Samma fakturor, men lagda på huvudprojektet
SELECT
    [FCProjectID]          = fcp.HuvudFCProjectID
    ,[LeverantörID]        = f.LeverantörID
    ,[LeverantörfakturaID] = f.LeverantörfakturaID
    ,[FakturastatusID]     = f.FakturastatusID
    ,[DateID]              = f.DateID
    ,[Nettosumma]          = f.Nettosumma
    ,[Fakturanummer]       = f.Fakturanummer
    ,[Löpnummer]           = f.Löpnummer
FROM [dw].[fact_Leverantörfaktura] f
    INNER JOIN dw.base_FCProject fcp ON 
        fcp.ProjektID = f.ProjektID
WHERE fcp.HuvudFCProjectID IS NOT NULL;



GO
