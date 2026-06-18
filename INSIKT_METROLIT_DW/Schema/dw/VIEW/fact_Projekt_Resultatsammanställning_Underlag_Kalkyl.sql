SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE view [dw].[fact_Projekt_Resultatsammanställning_Underlag_Kalkyl] as
	select 
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[Amount] = sum(f.[Kalkyl])

	from
		[dw].[fact_Projekt_Planning] f
		inner join [dw].[base_Konto] k on
			k.[KontoID] = f.[KontoID]
	 where
	 	k.[Code] BETWEEN 4000 AND 4999      
	group by 
		f.FCProjectID
		,f.FCVersionID




GO
