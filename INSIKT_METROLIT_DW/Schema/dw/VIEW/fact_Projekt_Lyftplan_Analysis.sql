





CREATE view [dw].[fact_Projekt_Lyftplan_Analysis] as 
(
	select
		[ID] = f.[ID]
		,[FCProjectID] = f.[FCProjectID]
		,[LyftBelopp] = f.[LyftBelopp]
		,[InnehålletBelopp] = f.[InnehålletBelopp]
		,[FaktureratBelopp] = f.[FaktureratBelopp]
		,[ÅterståendeBelopp] = f.[ÅterståendeBelopp]
		,[Kontraktsumma] = f.[Kontraktsumma]
		,[RowTypeID] = f.[RowTypeID]
	from [dw].[fact_Projekt_Lyftplan] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
	where 
		isnull(fcp.[IsDeleted], 0) = 0
)

