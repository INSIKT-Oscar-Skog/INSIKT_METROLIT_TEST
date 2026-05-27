CREATE function [app].[MonthID]
(
	@DateID int
) returns int
with schemabinding
as
begin
	return
	(
		@DateID / 100
	)
end
