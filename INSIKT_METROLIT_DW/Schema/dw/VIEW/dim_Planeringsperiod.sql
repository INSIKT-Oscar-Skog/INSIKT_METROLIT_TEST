SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE view [dw].[dim_Planeringsperiod] as 
select
    t.FiscalPeriodID
	,t.Year
    ,t.DateiD
    ,t.MonthID
    ,t.FiscalPeriodName
    ,t.MonthNameWithYear
	,t.FiscalYear
    ,t.FiscalPeriod
    ,t.FiscalDateID
    ,t.MonthName
    ,t.MonthShortName
    ,t.MonthShortNameWithYear
	,[PasseradMånad] = IIF([app].[MonthID](t.[DateID]) < [app].[MonthID]([app].[GetDateID](GETDATE())), 1, 0)
from
    dw.dim_Time t
where
    t.Day = 1

GO
