SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE view [dw].[fact_Projekt_Tidrapport_Analysis] as 
(
SELECT 
    [FCProjectID] = f.FCProjectID
    ,[AffärsområdeID] = f.AffärsområdeID
    ,[AnställdID]  = f.AnställdID
    --,[RollID]
    ,[MonthID] = f.MonthID
    ,[DateID] = f.MonthID * 100 + 1
    --,KontoID
    ,[Timmar] = f.Timmar
    --,SUM([Kostnad]) as UtfallKostnad
  FROM [INSIKT_METROLIT_DW].[dw].[fact_Projekt_Tidrapport] f

UNION ALL
-- Samma rader upprullade på huvudprojektet
SELECT 
    [FCProjectID]     = fcp.HuvudFCProjectID
    ,[AffärsområdeID] = f.AffärsområdeID
    ,[AnställdID]     = f.AnställdID
    ,[MonthID]        = f.MonthID
    ,[DateID]         = f.MonthID * 100 + 1
    ,[Timmar]         = f.Timmar
FROM [dw].[fact_Projekt_Tidrapport] f
    INNER JOIN dw.base_FCProject fcp ON
        fcp.FCProjectID = f.FCProjectID
WHERE fcp.HuvudFCProjectID IS NOT NULL

 )

GO
