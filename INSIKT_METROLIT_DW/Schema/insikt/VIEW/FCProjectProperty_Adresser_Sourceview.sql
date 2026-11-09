SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE view [insikt].[FCProjectProperty_Adresser_Sourceview] as

-- contactPointType 1 är general och contactPointType 9 är Arbetsplatskontor
with adresser as(
select
	FCProjectPropertyID = 28 -- 'Leveransadress för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_streetAddress,'')
	--select *
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 1
union all
select
	FCProjectPropertyID = 30 -- 'Postnr för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_postcode,'')
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 1
union all
select
	FCProjectPropertyID = 31 -- 'Ort för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_place,'')
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 1
union all
select
	FCProjectPropertyID = 23 -- 'Leveransadress för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_streetAddress,'')
	--select *
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 9
union all
select
	FCProjectPropertyID = 24 -- 'Postnr för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_postcode,'')
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 9
union all
select
	FCProjectPropertyID = 25 -- 'Ort för byggarbetsplats'
	,projectId
	,ValueNumeric = null
	,ValueString = nullif(address_place,'')
from
 [INSIKT_METROLIT_SA].[unit4].[ProjectDetails_contactPoints]
where
	companyId = '34'
	and contactPointType = 9
)
select
	FCProjectPropertyID = a.FCProjectPropertyID
	,ProjectCode = fcp.Code
	,ValueNumeric = a.ValueNumeric
	,ValueString  = a.ValueString
from
	adresser a
	inner join insikt.FCProject_SourceView fcp on
			fcp.Code = a.projectId
union all
select
	FCProjectPropertyID = a.FCProjectPropertyID
	,ProjectCode = fcp.Code
	,ValueNumeric = a.ValueNumeric
	,ValueString  = a.ValueString
from
	adresser a
	inner join insikt.FCProject_SourceView fcp on
			fcp.ParentCode = a.projectId

GO
