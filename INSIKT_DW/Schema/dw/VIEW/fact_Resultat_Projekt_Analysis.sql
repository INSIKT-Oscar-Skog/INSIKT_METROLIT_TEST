
CREATE view [dw].[fact_Resultat_Projekt_Analysis] as 
select
    [FCProjectID] = f.FCProjectID
    ,[ProjektID] = f.ProjektID
    ,[MonthID] = f.MonthID
    ,[DateID] = f.MonthID * 100 + 1
   
    ,[KontoID] = f.KontoID
    ,[Amount] = f.Amount
from
    [dw].[fact_Resultat_Projekt] f

