SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE view [dw].[fact_Projekt_Leverantörfaktura_Analysis] as
(
   select
       [ID] = f.ID
      ,[FCProjectID] = fcp.FCProjectID
      ,[LeverantörID] = f.LeverantörID
      ,[LeverantörfakturaID] = f.LeverantörfakturaID
      ,[FakturastatusID] = f.FakturastatusID
      ,[DateID] = f.DateID
      ,[Nettosumma] = f.Nettosumma
      ,[Fakturanummer] = f.Fakturanummer
      ,[Löpnummer] = f.Löpnummer
  FROM [dw].[fact_Leverantörfaktura] f
       inner join dw.base_FCProject fcp on 
			fcp.ProjektID = f.ProjektID

)




GO
