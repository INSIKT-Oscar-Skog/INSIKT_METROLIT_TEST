SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE view [dw].[dim_PlanningPeriod]
as
    select
        t.*
		,[PasseradMånad] = IIF([app].[MonthID](t.[DateID]) < [app].[MonthID]([app].[GetDateID](GETDATE())), 1, 0)
    from
        dw.dim_Time t
    where 
		[Day] =1
	union
	SELECT 
		[DateID] = app.DateAddMonth(DateID,876)
		,[Date]   = app.GetDate(app.DateAddMonth(app.GetDateID([Date]),876))
		,[DateName] = replace(DateName,'2026','2099')
		,[Year]	= 2099
		,[YearName] = 2099
		,[Halfyear] = 2
		,[HalfyearID] = REPLACE([HalfyearID], '2026', '2099')
		,[HalfyearName] = REPLACE([HalfyearName], '2026', '2099')
		,[HalfyearNameWithYear] = REPLACE([HalfyearNameWithYear], '2026', '2099')
		,[ThreePartYear] = REPLACE([ThreePartYear], '2026', '2099')
		,[ThreePartYearID] = REPLACE([ThreePartYearID], '2026', '2099')
		,[ThreePartYearName] = REPLACE([ThreePartYearName], '2026', '2099')
		,[ThreePartYearNameWithYear] = REPLACE([ThreePartYearNameWithYear], '2026', '2099')
		,[Quarter] = REPLACE([Quarter], '2026', '2099')
		,[QuarterID] = REPLACE([QuarterID], '2026', '2099')
		,[QuarterName] = REPLACE([QuarterName], '2026', '2099')
		,[QuarterNameWithYear] = REPLACE([QuarterNameWithYear], '2026', '2099')
		,[Month] = REPLACE([Month], '2026', '2099')
		,[MonthID] = REPLACE([MonthID], '2026', '2099')
		,[MonthName] = REPLACE([MonthName], '2026', '2099')
		,[MonthNameWithYear] = REPLACE([MonthNameWithYear], '2026', '2099')
		,[MonthShortName] = REPLACE([MonthShortName], '2026', '2099')
		,[MonthShortNameWithYear] = REPLACE([MonthShortNameWithYear], '2026', '2099')
		,[Week] = REPLACE([Week], '2026', '2099')
		,[WeekID] = REPLACE([WeekID], '2026', '2099')
		,[WeekName] = REPLACE([WeekName], '2026', '2099')
		,[WeekNameWithYear] = REPLACE([WeekNameWithYear], '2026', '2099')
		,[YearForWeek] = REPLACE([YearForWeek], '2026', '2099')
		,[YearForWeekName] = REPLACE([YearForWeekName], '2026', '2099')
		,[Day] = REPLACE([Day], '2026', '2099')
		,[DayName] = REPLACE([DayName], '2026', '2099')
		,[DayOfWeek] = REPLACE([DayOfWeek], '2026', '2099')
		,[DayOfWeekName] = REPLACE([DayOfWeekName], '2026', '2099')
		,[DayOfYear] = REPLACE([DayOfYear], '2026', '2099')
		,[DayOfYearName] = REPLACE([DayOfYearName], '2026', '2099')
		,[DayOfYearWithYear] = REPLACE([DayOfYearWithYear], '2026', '2099')
		,[FiscalYear] = REPLACE([FiscalYear], '2027', '2100') --'2026', '2099')
		,[FiscalYearName] = REPLACE([FiscalYearName], '2026/2027', '2099/2100')	--'2026', '2099')
		,[FiscalPeriod] = REPLACE([FiscalPeriod], '2026', '2099')	--'2026', '2099')
		,[FiscalPeriodID] = replace(REPLACE([FiscalPeriodID], '2026', '2099'),'2027','2099') --'2026', '2099')
		,[FiscalPeriodName] = replace(REPLACE([FiscalPeriodName], '2026', '2099'),'2027','2099')	--'2026', '2099')
		,[FiscalPeriodNameWithYear] = REPLACE([FiscalPeriodNameWithYear], '2027', '2100') --'2026', '2099')
		,[FiscalQuarter] = REPLACE([FiscalQuarter], '2026', '2099')
		,[FiscalQuarterID] = REPLACE([FiscalQuarterID], '2027', '2100') --'2026', '2099')
		,[FiscalQuarterName] = REPLACE([FiscalQuarterName], '2026', '2099')
		,[FiscalQuarterNameWithYear] = REPLACE([FiscalQuarterNameWithYear], '2027', '2100') --'2026', '2099')
		,[IsHoliday] = REPLACE([IsHoliday], '2026', '2099')
		,[HolidayName] = REPLACE([HolidayName], '2026', '2099')
		,[IsWorkday] = REPLACE([IsWorkday], '2026', '2099')
		,[FiscalThreePartYear] = REPLACE([FiscalThreePartYear], '2026', '2099')
		,[FiscalThreePartYearID] = REPLACE([FiscalThreePartYearID], '2027', '2100') --'2026', '2099')
		,[FiscalThreePartYearName] = REPLACE([FiscalThreePartYearName], '2026', '2099')
		,[FiscalThreePartYearNameWithYear] = REPLACE([FiscalThreePartYearNameWithYear], '2027', '2100') --'2026', '2099')
		,[FiscalDateID] = REPLACE([FiscalDateID], '2027', '2100') --'2026', '2099')
		,[PasseradMånad] = IIF([app].[MonthID](t.[DateID]) < [app].[MonthID]([app].[GetDateID](GETDATE())), 1, 0)
  FROM 
	[dw].[dim_Time] t
  where 
	DateID in(20260901,20261001,20261101,20261201,20270101)
	

GO
