SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dw].[fact_Projekt_BetalplanRad_Filter] as
select 
	BetalplanRadID
	,FCProjectID
	,BetalplanradFilter = case when BetalplanRadID between 1 and 17 or BetalplanRadID between 53 and 60  then 1 else null end
-- select * 
from 
	[dw].[base_BetalplanRad]
	cross join dw.base_FCProject

union

select
	BetalplanRadID = Betalplan.BetalplanRadID
	,FCProjectID = Betalplan.FCProjectID
	,BetalplanradFilter = 1
from
	dw.fact_Projekt_Betalplan_Planning betalplan


GO
