SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create VIEW [dw].[fact_Projekt_Prognos_Tider_Sourceview] AS

-- Underprojektens egna rader
SELECT 
    [FCProjectID]      = t.FCProjectID
    ,[KontoID]         = t.Property_KontoID
    ,[DateID]          = t.Property_DatumID
    ,[Referensnyckel]  = t.Property_Referensnyckel
    ,[TBelopp]         = t.Property_Summa
FROM insikt.FCObject_Tider t
    INNER JOIN dw.base_FCProject fcp ON
        fcp.FCProjectID = t.FCProjectID
WHERE ISNULL(t.IsDeleted, 0) = 0

UNION ALL

-- Samma rader upprullade på huvudprojektet
SELECT 
    [FCProjectID]      = fcp.HuvudFCProjectID
    ,[KontoID]         = t.Property_KontoID
    ,[DateID]          = t.Property_DatumID
    ,[Referensnyckel]  = t.Property_Referensnyckel
    ,[TBelopp]         = t.Property_Summa
FROM insikt.FCObject_Tider t
    INNER JOIN dw.base_FCProject fcp ON
        fcp.FCProjectID = t.FCProjectID
WHERE ISNULL(t.IsDeleted, 0) = 0
    AND fcp.HuvudFCProjectID IS NOT NULL


GO
