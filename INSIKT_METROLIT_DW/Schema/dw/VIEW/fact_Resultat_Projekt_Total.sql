SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create view [dw].[fact_Resultat_Projekt_Total] as
select 
	[FCProjectID] = f.FCProjectID
    ,[ProjektID] = null
    ,[MonthID] = null
    --,[AktivitetID] = null
    ,[KontoID] = null
    ,[Amount] = sum(Amount)
from
	[dw].[fact_Resultat_Projekt] f 
group by
	f.[FCProjectID]

GO
