SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   view [dw].[fact_Resultat_Projekt_SourceView] as
	select 
		[FCProjectID] = fcp.[FCProjectID]
	    ,[KontoID] = f.[KontoID]
		--,[AktivitetID] = f.AktivitetID
		,[MonthID] = t.MonthID
		,[ProjektID] = f.[ProjektID]
		,[Amount] = sum(f.Amount)
	from
		dw.fact_GeneralLedger f
		inner join dw.base_FCProject fcp on 
			fcp.ProjektID = f.ProjektID
		inner join [dw].[dim_Time] t on 
			t.DateID = f.PostingDateID
		inner join dw.base_Konto k on
			k.KontoID = f.KontoID
	
	group by 
		[FCProjectID]
		,f.[KontoID]
		--,f.AktivitetID
		,[MonthID]
		,f.[ProjektID]

GO
