SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_Periodisering_Planning_Underlag_Metod_Backup] as
select
    FCProjectID = null
    ,FCVersionID = null
    ,PeriodiseringsMetod = null -- 'Platt'|'Manuell'
    -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
	,[KontoID] = null
    ,StartMonthID = null
    ,EndMonthID = null

GO
