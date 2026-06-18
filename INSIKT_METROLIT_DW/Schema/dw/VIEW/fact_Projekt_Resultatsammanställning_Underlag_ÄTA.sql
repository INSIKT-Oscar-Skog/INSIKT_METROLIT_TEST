SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE view [dw].[fact_Projekt_Resultatsammanställning_Underlag_ÄTA] as
	select 
		[FCProjectID] = f.[FCProjectID]
		,[FCVersionID] = f.[FCVersionID]
		,[Amount] = -sum(f.[ÄTABelopp])
	from
		[dw].[fact_Projekt_ÄTA] f

		inner join [dw].[base_Konto] k on
			k.[KontoID] = f.[KontoID]
	 where
	 	k.KontoID = 877      --Property_Avtalat
	group by 
		f.FCProjectID
		,f.FCVersionID




GO
