SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [insikt].[FCProject_Attestanter_Sourceview] as
with attestanter as(
select
	FCProjectPropertyID = 46 -- 'Attestant 1 - Rillion'
	,projectId
	,ValueNumeric = nullif(customFieldGroups_attestant_attestant_1_fx,'')
	,ValueString = null
from
	[INSIKT_METROLIT_SA].[unit4].[ProjectDetails]
union all
select
	FCProjectPropertyID = 47 -- 'Attestant 2 - Rillion'
	,projectId
	,ValueNumeric = nullif(customFieldGroups_attestant_attestant_2_fx,'')
	,ValueString = null
from
	[INSIKT_METROLIT_SA].[unit4].[ProjectDetails]
union all
select
	FCProjectPropertyID = 48 -- 'Attestant 3 - Rillion'
	,projectId
	,ValueNumeric = nullif(customFieldGroups_attestant_attestant_3_fx,'')
	,ValueString = null
from
	[INSIKT_METROLIT_SA].[unit4].[ProjectDetails]
union all
select
	FCProjectPropertyID = 49 -- 'Attestant Arbetschef - Rillion'
	,projectId
	,ValueNumeric = nullif(customFieldGroups_attestant_attestant_ac_fx,'')
	,ValueString = null
from
	[INSIKT_METROLIT_SA].[unit4].[ProjectDetails] 
union all
select
	FCProjectPropertyID = 50 -- 'Projektattestant för tid'
	,projectId
	,ValueNumeric = nullif(customFieldGroups_attestant_attestant_tid_fx,'')
	,ValueString = null
from
	[INSIKT_METROLIT_SA].[unit4].[ProjectDetails]
)
select
	FCProjectPropertyID = a.FCProjectPropertyID
	,ProjectCode = fcp.Code
	,ValueNumeric = cast(a.ValueNumeric as int)
	,ValueString  = cast(a.ValueString as nvarchar(max))
from
	attestanter a
	inner join insikt.FCProject_SourceView fcp on
			fcp.Code = a.projectId
union all
select
	FCProjectPropertyID = a.FCProjectPropertyID
	,ProjectCode = fcp.Code
	,ValueNumeric = cast(a.ValueNumeric as int)
	,ValueString  = cast(a.ValueString as nvarchar(max))
from
	attestanter a
	inner join insikt.FCProject_SourceView fcp on
			fcp.ParentCode = a.projectId

GO
