SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Projekt_Resultatsammanställning_Underlag_Fakturerat] as
	select 
		[FCProjectID] = fcp.[FCProjectID]
		,[Amount] = -sum(f.[Amount])
	from
		[dw].[fact_Projekt_Utfall] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[ProjektID] = f.[ProjektID]
		inner join [dw].[base_Konto] k on
			k.[KontoID] = f.[KontoID]
	 where
	 	k.[Code] BETWEEN 3000 AND 3999
	group by 
		fcp.[FCProjectID]



GO
