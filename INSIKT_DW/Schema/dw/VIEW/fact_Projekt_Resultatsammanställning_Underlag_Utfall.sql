


CREATE view [dw].[fact_Projekt_Resultatsammanställning_Underlag_Utfall] as
	select 
		[FCProjectID] = fcp.[FCProjectID]
		,[Amount] = sum(f.[Amount])
	from
		[dw].[fact_Projekt_Utfall] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[ProjektID] = f.[ProjektID]
		inner join [dw].[base_Konto] k on
			k.[KontoID] = f.[KontoID]
	 where
	 	k.[Code] BETWEEN 4000 AND 4999
	group by 
		fcp.[FCProjectID]



