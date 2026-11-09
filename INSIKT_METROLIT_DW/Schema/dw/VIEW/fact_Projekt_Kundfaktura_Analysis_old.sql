SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Projekt_Kundfaktura_Analysis_old] as
(
   select
		[ID] = f.ID
		,[FCProjectID] = fcp.FCProjectID
		,[KundID] = f.KundID
		,[KundfakturaID] = f.KundfakturaID
		,[FakturastatusID] = f.FakturastatusID
		,[DateID] = f.DateID
		,[Nettosumma] = f.Nettosumma
		,[Fakturanummer] = f.Fakturanummer
		,[Löpnummer] = f.Löpnummer
  FROM [dw].[fact_Kundfaktura] f
       inner join dw.base_FCProject fcp on 
			fcp.ProjektID = f.ProjektID
)

GO
