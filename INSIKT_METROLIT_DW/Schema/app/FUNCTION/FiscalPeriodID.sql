SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE function [app].[FiscalPeriodID]
(
	@Date datetime
	,@DefaultFiscalPeriodOffset int
) returns int 
with schemabinding
as
begin
	return
	(
		datepart(year,dateadd(month, @DefaultFiscalPeriodOffset, @Date)) * 100 + datepart(month,dateadd(month, @DefaultFiscalPeriodOffset, @Date))
	)
end

GO
