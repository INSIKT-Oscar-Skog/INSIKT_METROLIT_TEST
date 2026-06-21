SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Projekt_Utfall_SourceView_old] as
	select 
		[FCProjectID] = FCProjectID
	    ,[KontoID] = KontoID
		,[MonthID] = MonthID
		,[ProjektID] = ProjektID
		,[Amount] = sum(Amount)
	from (
    select 
        FCProjectID = fcp.[FCProjectID]
        ,KontoID    = case when k.[Code] between 7000 and 7599 then 992 else f.[KontoID] end
        ,MonthID    = t.[MonthID]
        ,ProjektID  = f.[ProjektID]
        ,Amount     = f.[Amount]
    from
        [dw].[fact_GeneralLedger] f
        inner join [dw].[base_FCProject] fcp on fcp.[ProjektID] = f.[ProjektID]
        inner join [dw].[dim_Time]       t   on t.[DateID]      = f.[PostingDateID]
        inner join [dw].[base_Konto]     k   on k.[KontoID]     = f.[KontoID]
    where k.[Code] >= 3000
    ) s
group by 
FCProjectID, 
KontoID, 
MonthID, 
ProjektID

GO
