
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

 )

