SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



create view [dw].[fact_Projekt_Periodisering_Planning_Underlag_Kalkyl_Backup] as
with facttable as
(
    select
        [f].[FCProjectID]
        ,[f].[FCVersionID]
		,[f].[KontoID]
        ,[f].[Kalkyl]
        ,[f].[NrOfIncUpdateRows]
    from
        dw.fact_Projekt_Planning_Sum f
)
select
    f.FCProjectID
    ,f.FCVersionID
	,f.KontoID
    ,Kalkyl = sum(f.Kalkyl)
    ,NrOfIncUpdateRows = sum(f.NrOfIncUpdateRows)
from
    facttable f
group by 
    f.FCProjectID
    ,f.FCVersionID
	,f.KontoID

GO
