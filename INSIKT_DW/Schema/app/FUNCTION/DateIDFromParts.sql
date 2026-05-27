CREATE function [app].[DateIDFromParts]
(
	@Year int
	,@Month int
	,@Day int
) returns int 
with schemabinding
as
begin
	return
	(
		@Year * 10000
		+
		@Month * 100
		+
		@Day
	)
end
