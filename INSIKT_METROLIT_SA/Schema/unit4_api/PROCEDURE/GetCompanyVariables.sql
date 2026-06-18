SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create procedure unit4_api.GetCompanyVariables
(
	@CompanyID nvarchar(10)
)
as
if @CompanyID  is null
	select 
		CompanyID
		,Name
		,FromPeriod
	from
		unit4_api.Company
where 
	ExtractData = 1
else
	select 
		CompanyID
		,Name
		,FromPeriod
	from
		unit4_api.Company
	where
		CompanyID = @CompanyID

GO
