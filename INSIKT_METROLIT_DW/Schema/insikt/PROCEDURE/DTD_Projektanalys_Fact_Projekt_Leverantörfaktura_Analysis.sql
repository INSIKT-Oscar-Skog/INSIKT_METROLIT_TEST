SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_Projektanalys_Fact_Projekt_Leverantörfaktura_Analysis]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	select ID
	into #DTD
	from [dw].[fact_Projekt_Leverantörfaktura_Analysis] f
		inner join #DrillthroughID dtd ON
			f.[DateID] = dtd.[Datum_DateID] and
			f.[FakturastatusID] = dtd.[Fakturastatus_FakturastatusID] and
			f.[FCProjectID] = dtd.[INSIKTProjekt_FCProjectID] and
			f.[LeverantörfakturaID] = dtd.[Leverantörfaktura_LeverantörfakturaID]




	select 
		[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
	   ,[Kund] = case when [Leverantör].[LeverantörID] < 0 then '' else [Leverantör].DisplayName end
	   ,[Fakturastatus] = case when [Fakturastatus].[FakturastatusID] < 0 then '' else [Fakturastatus].DisplayName end
	   ,[Belopp] = f.Nettosumma
	   ,[Fakturanummer] = f.Fakturanummer
	   ,[Faktura] = 'select dc.FileContent from insikt_metrolit_sa.unit4.Documents dc
						inner join insikt_metrolit_sa.unit4.DocumentArchive da on
							da.docGuid = dc.ID
						where
							da.index2 = ''' + RTRIM(gl.VOUCHER_NO) + ''''
						+ 'and da.status = ''N'''
        ,[Fakturakonfiguration] = 5

	from [dw].[fact_Projekt_Leverantörfaktura_Analysis] f
		inner join #DTD dtd on
			f.ID = dtd.ID

	inner join [dw].[dim_Time] Datum on [Datum].[DateID] = f.[DateID]
	inner join  [dw].[base_Leverantör] [Leverantör] on [Leverantör].[LeverantörID] = f.[LeverantörID]
	inner join [dw].[base_Fakturastatus] Fakturastatus on [Fakturastatus].[FakturastatusID] = f.[FakturastatusID]
	left join [dw].[fact_GeneralLedger] gl 
        on gl.Referensnummer = RTRIM(CAST(f.Fakturanummer AS varchar(50)))



	--select dc.FileContent from insikt_metrolit_sa.unit4.Documents dc        inner join insikt_metrolit_sa.unit4.DocumentArchive da on         da.docGuid = dc.ID        where         da.index2 = '2622'and da.status = 'N'






GO
