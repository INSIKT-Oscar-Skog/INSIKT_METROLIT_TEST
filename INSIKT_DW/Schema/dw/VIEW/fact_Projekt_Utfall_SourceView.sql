

CREATE view [dw].[fact_Projekt_Utfall_SourceView] as
	select 
		[FCProjectID] = fcp.[FCProjectID]
	    ,[KontoID] = f.[KontoID]
		,[MonthID] = t.[MonthID]
		,[ProjektID] = f.[ProjektID]
		,[Amount] = sum(f.[Amount])
	from
		[dw].[fact_GeneralLedger] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[ProjektID] = f.[ProjektID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[PostingDateID]
		inner join [dw].[base_Konto] k on
			k.[KontoID] = f.[KontoID]
	 where
	 	k.[Code] >= 3000
	group by 
		fcp.[FCProjectID]
		,f.[KontoID]
		,t.[MonthID]
		,f.[ProjektID]

