SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create procedure [unit4_api].[GetCompanyAndAttributeVariables]
(
	@CompanyID nvarchar(10)
)
as
if @CompanyID  is null
	Select 
		c.CompanyID,
		c.Name,
		c.FromPeriod,
		a.AttributeId,
		a.AttributeName
	from unit4_api.Company c
		cross join unit4_api.Attributes a
	Where c.ExtractData = 1 and a.ExtractData = 1
else
	Select 
		c.CompanyID,
		c.Name,
		c.FromPeriod,
		a.AttributeId,
		a.AttributeName
	from unit4_api.Company c
		cross join unit4_api.Attributes a
	Where c.ExtractData = 1 and a.ExtractData = 1 and CompanyID = @CompanyID

GO
