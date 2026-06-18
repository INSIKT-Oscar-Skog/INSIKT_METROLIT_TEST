SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_Periodisering_Planning_Underlag_Metod] as
select
    FCProjectID = f.FCProjectID
    ,FCVersionID = f.FCVersionID
    -- FLER KODDELAR: Om periodisering ska ske pÃ¥ fler koddelar lÃ¤ggs de till hÃ¤r
    ,KontoID = f.KontoID
    ,PeriodiseringsMetod = iif(f.[Periodiseringsmetod] = 2, 'Manuell', 'Platt') -- 'Platt'|'Manuell'
    ,StartMonthID = app.MonthID(f.Startdatum)
    ,EndMonthID = app.MonthID(f.Slutdatum)
	,NrOfIncUpdateRows = f.NrOfIncUpdateRows
	-- select * 
	from dw.fact_Projekt_Projektkalkyl_Periodisering_Planning_sum f

GO
