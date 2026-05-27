CREATE function [app].[GetDateID]
(
	@date datetime
) returns int 
with schemabinding
as
begin
	return
	(
		year(@date) * 10000 + month(@date) * 100 + day(@date)
	)
end
