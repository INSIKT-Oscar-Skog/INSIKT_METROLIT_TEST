


CREATE view [dw].[fact_Projekt_BetalplanRad_Filter] as
select 
	BetalplanRadID
	,BetalplanradFilter = 1 --case when BetalplanRadID between 1 and 22 or BetalplanRadID between 53 and 60  then 1 else null end
	--- select * 
from [dw].[base_BetalplanRad]

