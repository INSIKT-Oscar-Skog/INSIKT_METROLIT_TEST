SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE view [insikt].[ProjectCalcVersionAbleToStart] as


select
	[FCVersionID] = fcv.[ID]
	,[OpenFromDateID] = [app].[DateAddMonth](MIN(t.[DateID]), -1) + 14
	,[OpenToDateID] = Max(t.DateID) --null --[app].[FirstOfMonth](MAX(t.[DateID])) + 13
from [dw].[dim_Time] t
	inner join  [INSIKT_METROLIT_SYS].[dbo].[FCVersion] fcv on 
		fcv.[PeriodMonth] = t.[MonthID]
where
	fcv.[Type] = 8 --Projektprognos (Månad) 
group by
	fcv.[ID]




GO
