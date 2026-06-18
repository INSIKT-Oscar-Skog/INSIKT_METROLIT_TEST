SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_Projektanalys_Fact Resultat Projekt Analysis]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	select distinct f.AktivitetID, f.DateID, f.FCProjectID, f.ProjektID, f.KontoID, f.MonthID
	into #DTD
	from [dw].[fact_Resultat_Projekt_Analysis] f
		inner join #DrillthroughID dtd ON
			f.[AktivitetID] = dtd.[Aktivitet_AktivitetID] and
			f.[DateID] = dtd.[Datum_DateID] and
			f.[FCProjectID] = dtd.[INSIKT Projekt_FCProjectID]

	select
		[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end

		,[Transaktionstyp] = case when [Transaktionstyp].[GLTransactionTypeID] < 0 then '' else 
		 [Transaktionstyp].DisplayName end
		,[Konto] = case when [Konto].[KontoID] < 0 then '' else 
		 [Konto].DisplayName end
		, [Aktivitet] = [Aktivitet].DisplayName 
		,[Kostnadsbärare] = case when [Kostnadsbärare].[KostnadsbärareID] < 0 then '' else 
		 [Kostnadsbärare].DisplayName end
		,[Kostnadsställe] = case when [Kostnadsställe].[KostnadsställeID] < 0 then '' else 
		 [Kostnadsställe].DisplayName end
		,[Projekt] = case when [Projekt].[ProjektID] < 0 then '' else 
		 [Projekt].DisplayName end	
		,[Belopp] = f.[Amount]
		,[Antal] = f.[Number]
		, Faktura = case when f.Ver_Nr = NULL then Null  
					else 'select 1 as CompanyId, ' + cast(f.Ver_Nr as varchar(50)) + ' as InvoiceNumber'
					end

		, InvoiceLinkConfigurationID	= 5
	 from
        dw.fact_GeneralLedger f								
            inner join [dw].[dim_Time] Datum on
                [Datum].[DateID] = f.[PostingDateID]
            inner join #DTD dtd on
                dtd.AktivitetID = f.AktivitetID
                and dtd.MonthID = Datum.MonthID
                and dtd.ProjektID = f.ProjektID
                and dtd.KontoID = f.KontoID
							
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = f.[KontoID]

            inner join [dw].[base_Kostnadsbärare] [Kostnadsbärare] on
                [Kostnadsbärare].[KostnadsbärareID] = f.[KostnadsbärareID]

            inner join [dw].[base_Kostnadsställe] [Kostnadsställe] on
                [Kostnadsställe].[KostnadsställeID] = f.[KostnadsställeID]

            inner join dw.base_Aktivitet [Aktivitet] on 
                [Aktivitet].[AktivitetID]= f.AktivitetID
                                
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = f.[ProjektID]
                                
            inner join [dw].[base_GLTransactionType] [Transaktionstyp] on
                [Transaktionstyp].[GLTransactionTypeID] = f.[GLTransactionTypeID]


GO
