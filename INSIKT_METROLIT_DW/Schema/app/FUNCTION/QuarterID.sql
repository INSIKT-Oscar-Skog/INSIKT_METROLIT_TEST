CREATE function [app].[QuarterID]
(
	@DateID int
) returns int 
with schemabinding
as
begin
	return
	(
		((@DateID / 100 % 100 - 1) / 3 + 1) + (@DateID / 10000) * 10
	)
end
