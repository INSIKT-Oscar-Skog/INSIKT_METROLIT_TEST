SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE view [dw].[fact_Projekt_Tidrapport_SourceView_old] as

with sourceData as 
(
	select 
		[AffärsområdeID] = f.[AffärsområdeID]
		,[FCProjectID] = fcp.[FCProjectID]
		,[ProjektID] = f.[ProjektID]
		,[MonthID] = t.[MonthID]
		,[AnställdID] = f.[AnställdID]
		--,[KontoID] = f.[KontoID]
		,[Timmar] = SUM(f.[Timmar])
		--,[Löneart] = f.Löneart
		--,[Kostnad] = SUM(f.[Kostnad])
	--select * 
	from [dw].[fact_Tidrapport] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[ProjektID] = f.[ProjektID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[PostingDateID]
		--inner join [dw].[base_Konto] k on
			--k.[KontoID] = f.[KontoID]
	group by 
		f.[AffärsområdeID]
		,fcp.[FCProjectID]
		,f.[ProjektID]
		,t.[MonthID]
		,f.[AnställdID]
		--,f.Löneart
		--,f.[KontoID]
)
select 
	[AffärsområdeID] = f.[AffärsområdeID]
	,[FCProjectID] = f.[FCProjectID]
	,[ProjektID] = f.[ProjektID]
	,[MonthID] = f.[MonthID]
	,[AnställdID] = f.[AnställdID]
	--,[KontoID] = f.[KontoID]
	,[Timmar] = SUM(f.[Timmar])
	--,[Löneart] = f.Löneart
	--,[Kostnad] = SUM(f.[Kostnad])
from sourceData f
group by 
	f.[AffärsområdeID]
	,f.[FCProjectID]
	,f.[ProjektID]
	,f.[MonthID]
	,f.[AnställdID]
	--,f.[KontoID]
	--,f.Löneart




GO
