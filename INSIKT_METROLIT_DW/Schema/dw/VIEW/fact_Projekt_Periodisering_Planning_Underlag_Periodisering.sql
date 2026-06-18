SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create view dw.fact_Projekt_Periodisering_Planning_Underlag_Periodisering as
with facttable as
(
    select
        [f].[FCProjectID]
        ,[f].[FCVersionID]
        -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
        ,[f].[KontoID]
        ,[f].[PeriodiseratBelopp]
        ,[f].[NrOfIncUpdateRows]
        ,ManuellMånad = isnull(m.ManuellMånad, 0)
    from
        dw.fact_Projekt_Periodisering_Planning_Sum f
            left join dw.fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader m on
                f.FCProjectID = m.FCProjectID
                and f.FCVersionID = m.FCVersionID
                and f.MonthID = m.MonthID
                -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
                and f.KontoID = m.KontoID
)
select
    f.FCProjectID
    ,f.FCVersionID
    -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
    ,KontoID = f.KontoID
    ,PeriodiseratBelopp = sum(f.PeriodiseratBelopp)
    ,NrOfIncUpdateRows = sum(f.NrOfIncUpdateRows)
    ,AntalManuellaMånader = sum(f.ManuellMånad)
from
    facttable f
group by
    f.FCProjectID
    ,f.FCVersionID
    -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
    ,f.KontoID

GO
