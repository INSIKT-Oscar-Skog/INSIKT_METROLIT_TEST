SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dw].[fact_Projekt_Utfall_SourceView] AS
WITH sourceData AS
(
    SELECT 
        [FCProjectID]       = fcp.[FCProjectID]
        ,[HuvudFCProjectID] = fcp.[HuvudFCProjectID]
        ,[KontoID]          = CASE WHEN k.[Code] BETWEEN 7000 AND 7599 THEN 992 ELSE f.[KontoID] END
        ,[MonthID]          = t.[MonthID]
        ,[ProjektID]        = f.[ProjektID]
        ,[Amount]           = f.[Amount]
    FROM [dw].[fact_GeneralLedger] f
        INNER JOIN [dw].[base_FCProject] fcp ON fcp.[ProjektID] = f.[ProjektID]
        INNER JOIN [dw].[dim_Time]       t   ON t.[DateID]      = f.[PostingDateID]
        INNER JOIN [dw].[base_Konto]     k   ON k.[KontoID]     = f.[KontoID]
    WHERE k.[Code] >= 3000
)
-- Underprojektens egna rader (som tidigare)
SELECT 
    [FCProjectID]
    ,[KontoID]
    ,[MonthID]
    ,[ProjektID]
    ,[Amount] = SUM([Amount])
FROM sourceData
GROUP BY 
    [FCProjectID]
    ,[KontoID]
    ,[MonthID]
    ,[ProjektID]

UNION ALL

-- Huvudprojektens rader: summera upp underprojekten på HuvudFCProjectID
SELECT 
    [FCProjectID] = [HuvudFCProjectID]
    ,[KontoID]
    ,[MonthID]
    ,[ProjektID]  = -3
    ,[Amount]     = SUM([Amount])
FROM sourceData
WHERE [HuvudFCProjectID] IS NOT NULL
GROUP BY 
    [HuvudFCProjectID]
    ,[KontoID]
    ,[MonthID];

GO
