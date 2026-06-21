SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dw].[fact_Projekt_Tidrapport_SourceView] AS
WITH sourceData AS
(
    SELECT 
        [AffärsområdeID]    = f.[AffärsområdeID]
        ,[FCProjectID]      = fcp.[FCProjectID]
        ,[HuvudFCProjectID] = fcp.[HuvudFCProjectID]
        ,[ProjektID]        = f.[ProjektID]
        ,[MonthID]          = t.[MonthID]
        ,[AnställdID]        = f.[AnställdID]
        ,[Timmar]           = SUM(f.[Timmar])
    FROM [dw].[fact_Tidrapport] f
        INNER JOIN [dw].[base_FCProject] fcp ON 
            fcp.[ProjektID] = f.[ProjektID]
        INNER JOIN [dw].[dim_Time] t ON 
            t.[DateID] = f.[PostingDateID]
    GROUP BY 
        f.[AffärsområdeID]
        ,fcp.[FCProjectID]
        ,fcp.[HuvudFCProjectID]
        ,f.[ProjektID]
        ,t.[MonthID]
        ,f.[AnställdID]
)
-- Underprojektens egna rader (som tidigare)
SELECT 
    [AffärsområdeID]
    ,[FCProjectID]
    ,[ProjektID]
    ,[MonthID]
    ,[AnställdID]
    ,[Timmar]
FROM sourceData

UNION ALL

-- Huvudprojektens rader: summera upp underprojekten på HuvudFCProjectID
SELECT 
    [AffärsområdeID]
    ,[FCProjectID] = [HuvudFCProjectID]
    ,[ProjektID]   = -3          -- huvudprojektet saknar eget ProjektID
    ,[MonthID]
    ,[AnställdID]
    ,[Timmar]      = SUM([Timmar])
FROM sourceData
WHERE [HuvudFCProjectID] IS NOT NULL
GROUP BY 
    [AffärsområdeID]
    ,[HuvudFCProjectID]
    ,[MonthID]
    ,[AnställdID];

GO
