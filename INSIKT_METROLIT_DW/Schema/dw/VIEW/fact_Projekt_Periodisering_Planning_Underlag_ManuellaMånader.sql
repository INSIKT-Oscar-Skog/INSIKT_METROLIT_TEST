SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create view dw.fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader as
select
        [FCProjectID] = [f].[FCProjectID]
        ,[FCVersionID] = [f].[FCVersionID]
        -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
        ,[KontoID] = [f].[KontoID]
        ,[MonthID] = [f].[MonthID]
        ,[PeriodiseratBelopp] = sum([f].[PeriodiseratBelopp])
        ,NrOfIncUpdateRows = sum([f].[NrOfIncUpdateRows])
        ,ManuellMånad = 1
from
    dw.fact_Projekt_Periodisering_Planning_Sum f
where
    abs(f.PeriodiseratBelopp) > 0.00001
group by
    [f].[FCProjectID]
    ,[f].[FCVersionID]
    -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
    ,[f].[KontoID]
    ,[f].[MonthID]

GO
