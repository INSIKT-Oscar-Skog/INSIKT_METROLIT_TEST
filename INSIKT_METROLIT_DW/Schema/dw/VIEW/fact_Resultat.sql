




CREATE VIEW [dw].[fact_Resultat] as
select
	[ID] = f.[ID]
	,[PostingDateID] = f.[PostingDateID]
	,[KontoID] = f.[KontoID]
	,[BolagID] = f.[BolagID]
	,[AffärsområdeID] = f.[AffärsområdeID]
	,[ProjektID] = f.[ProjektID]
	,[MotpartID] = f.[motpartID]
	,[GLTransactionTypeID] = f.[GLTransactionTypeID]
	,[Amount] = -f.Amount
	,[Number] = f.[Number]
	,[RowTypeID] = f.[RowTypeID]
	,[VerNr] = f.VOUCHER_NO
	,[VerText] = f.vertext
	,[SA_SourceSystemID] = f.[SA_SourceSystemID]
		
  ,Organisation_LeafID = dimOrg.Organisation_LeafID
from
  [dw].[fact_GeneralLedger] f
	inner join [dw].[dim_Resultatkonto] dim on
	  dim.KontoID = f.KontoID 
	inner join dw.dim_Organisation dimOrg on
	 
	  dimOrg.[BolagID] = f.[BolagID] 
	

