SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_Projektanalys_Fact_Projekt_Kundfaktura_Analysis_old]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	select ID
	into #DTD
	from [dw].[fact_Projekt_Kundfaktura_Analysis] f
		inner join #DrillthroughID dtd ON
			f.[DateID] = dtd.[Datum_DateID] and
			f.[FakturastatusID] = dtd.[Fakturastatus_FakturastatusID] and
			f.[FCProjectID] = dtd.[INSIKTProjekt_FCProjectID] and
			f.[KundfakturaID] = dtd.[Kundfaktura_KundfakturaID]

/* 
		TODO: Utifrån #DTD ska du här hämta upp raderna från faktatabellen och presentera dem snyggt för användaren
		Det är resultatet av denna SELECT som presenteras för användaren.
		Nedan är bara ett exempel att utgå från.

		InvoiceLinkConfigurationId används för att peka ut ID på konfigurationen för fakturavisning
	*/
	 --select
		-- [Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
		--,[Konto] = case when [Konto].[KontoID] < 0 then '' else [Konto].DisplayName end
		--,[Avdelning] = case when [Avdelning].[AvdelningID] < 0 then '' else [Avdelning].DisplayName end
		--,[Varugrupp] = case when [Varugrupp].[VarugruppID] < 0 then '' else [Varugrupp].DisplayName end
		--,[Belopp] = f.[Amount]
		--,[Antal] = f.[Number]
		--,[Vernr] = f.[VouNo]
		--,[Text] = f.[Txt]
		--,Faktura = [invLink].[InvoiceLinkUrl]
		--,InvoiceLinkConfigurationId = [invLink].[InvoiceLinkConfigurationID]

	-- from [dw].[fact_Resultat] f
	--	inner join #DTD dtd on
	--		f.ID = dtd.ID
			
	--	inner join [dw].[dim_Time] Datum on [Datum].[DateID] = f.[PostingDateID]
	--	inner join [dw].[base_Konto] [Konto] on [Konto].[KontoID] = f.[KontoID]
	--	inner join [dw].[base_Avdelning] [Avdelning] on [Avdelning].[AvdelningID] = f.[AvdelningID]
	--	inner join [dw].[base_Varugrupp] [Varugrupp] on [Varugrupp].[VarugruppID] = f.[VarugruppID]
									
	--	left join [dw].[fact_InvoiceLink] invLink on
	--				[invLink].[SA_SourceSystemID] = [f].[SA_SourceSystemID]
	--				and [invLink].[InvoiceDocumentID] = [f].[InvoiceDocumentID]



	select distinct
		[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
	   ,[Kund] = case when [Kund].[KundID] < 0 then '' else [Kund].DisplayName end
	   ,[Fakturastatus] = case when [Fakturastatus].[FakturastatusID] < 0 then '' else [Fakturastatus].DisplayName end
	   ,[Belopp] = f.Nettosumma
	   ,[Fakturanummer] = f.Fakturanummer
	   	,[Faktura]       = 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc
                            inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
                                da.docGuid = dc.ID
                            where
                                da.index2 = ''' + RTRIM(f.VOUCHER_NO) + ''''
                            + 'and da.status = ''N'''
        ,[Fakturakonfiguration] = 5

	from [dw].[fact_Projekt_Kundfaktura_Analysis] f
		inner join #DTD dtd on
			f.ID = dtd.ID

	inner join [dw].[dim_Time] Datum on [Datum].[DateID] = f.[DateID]
	inner join  [dw].[base_kund] [Kund] on [Kund].[KundID] = f.[KundID]
	inner join [dw].[base_Fakturastatus] Fakturastatus on [Fakturastatus].[FakturastatusID] = f.[FakturastatusID]
	--left join [dw].[fact_GeneralLedger] gl on
        --gl.Referensnummer = CAST(f.Fakturanummer AS varchar(50))







GO
