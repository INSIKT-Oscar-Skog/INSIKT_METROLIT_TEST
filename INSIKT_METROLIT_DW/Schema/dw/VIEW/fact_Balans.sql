SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Balans] as
select
	[ID] = f.[ID]
	,[PostingDateID] = f.[PostingDateID]
	,[KontoID] = f.[KontoID]
	,[BolagID] = f.[BolagID]
	,[AffärsområdeID] = f.[AffärsområdeID]
	,[ProjektID] = f.[ProjektID]
	,[MotpartID] = f.[MotpartID]
	,[GLTransactionTypeID] = f.[GLTransactionTypeID]
	,[Amount] = case when f.RowTypeID not in (10, 11) then f.Amount else null end
	,[Amount_YearOpeningBalance] = case when f.RowTypeID in (10, 11) then f.Amount else null end
	,[Number] = f.[Number]
	,[RowTypeID] = f.[RowTypeID]
	,[VerNr] = f.VOUCHER_NO
	,[VerText] = f.vertext
	,[SA_SourceSystemID] = f.[SA_SourceSystemID]
			
	,Organisation_LeafID = dimOrg.Organisation_LeafID
	--select *
from
  [dw].[fact_GeneralLedger] f
    inner join [dw].[dim_Balanskonto] dim on
      dim.KontoID = f.KontoID
  inner join dw.dim_Organisation dimOrg on
 dimOrg.[BolagID] = f.[BolagID] 

where PostingDateID > '20241231' -- de vill inte ha med gamal balans
 --order by MotpartID --413197

GO
