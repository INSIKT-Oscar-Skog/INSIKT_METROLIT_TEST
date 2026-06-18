SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[dim_Planeringsperiod_Projekt] as 
--
-- Används för att bygga dimensionen Planeringsperiod i Projekt. Ska nycklas mot FiscalPeriodID
-- Om brutet räkenskapsår använd MonthNameWithYear
--

--För att få med 20991X för betalplanen. bc\triandori
with TopTreFiscalPeriodID as
(
		select top 3 *
		from dw.dim_Planeringsperiod
		where FiscalPeriod in (10,11,12)
		order by 1 desc
)
,	mRows as
(
	select
	 FiscalPeriodID = (p.FiscalPeriodID) + (2099 - p.FiscalYear )*100
	,[Year] = 2099
    ,DateID = p.DateiD + (2099 - p.FiscalYear )*10000
    ,MonthID = app.MonthID(p.DateiD + (2099 - p.FiscalYear )*10000)
    ,MonthNameWithYear = left(p.MonthNameWithYear, len(p.MonthNameWithYear) - 4) + '2099'
    ,FiscalPeriod = p.FiscalPeriod
    ,FiscalDateID = p.FiscalDateID + (2099 - p.FiscalYear )*10000
    ,[MonthName] = p.MonthName
    ,MonthShortName = p.MonthShortName
    ,MonthShortNameWithYear = left(p.MonthShortNameWithYear, len(p.MonthShortNameWithYear)-4) + '2099'
	,PasseradMånad = 0
from
	TopTreFiscalPeriodID p
)
select
    p.FiscalPeriodID
	,p.Year
    ,p.DateID
    ,p.MonthID
    ,p.MonthNameWithYear
    ,p.FiscalPeriod
    ,p.FiscalDateID
    ,p.MonthName
    ,p.MonthShortName
    ,p.MonthShortNameWithYear
	,p.PasseradMånad
from
    --dw.dim_PlanningPeriod p
	dw.dim_Planeringsperiod p
union all
select
	*
from
	mRows
/*
select
    p.FiscalPeriodID
	,p.Year
    ,p.DateID
    ,p.MonthID
    ,p.MonthNameWithYear
    ,p.FiscalPeriod
    ,p.FiscalDateID
    ,p.MonthName
    ,p.MonthShortName
    ,p.MonthShortNameWithYear
	,p.PasseradMånad
from
    --dw.dim_PlanningPeriod p
	dw.dim_Planeringsperiod p
*/



GO
