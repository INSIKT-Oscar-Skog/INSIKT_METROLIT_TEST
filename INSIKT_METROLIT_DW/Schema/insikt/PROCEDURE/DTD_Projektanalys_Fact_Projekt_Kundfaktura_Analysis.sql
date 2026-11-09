SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [insikt].[DTD_Projektanalys_Fact_Projekt_Kundfaktura_Analysis]
(
	@measureUniqueName varchar(200),
	@userID int
)
as


	select distinct
		[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
	   ,[Kund] = case when [Kund].[KundID] < 0 then '' else [Kund].DisplayName end
	   ,[Fakturastatus] = case when [Fakturastatus].[FakturastatusID] < 0 then '' else [Fakturastatus].DisplayName end
	   ,[Belopp] = f.Nettosumma
	   ,[Fakturanummer] = f.Fakturanummer
	   	,[Faktura]       = case
								when exists (
									select 1
									from [INSIKT_METROLIT_SA].unit4.Documents dc
									inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on da.docGuid = dc.ID
									where da.index2 = CAST(f.Fakturanummer AS NVARCHAR(100))--f.VOUCHER_NO
									and da.status = 'N'
								)
								then 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc
										inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
											da.docGuid = dc.ID
										where
											da.index2 = ''' + CAST(f.Fakturanummer AS NVARCHAR(100)) + '''' --RTRIM(f.VOUCHER_NO) + ''''
										+ 'and da.status = ''N'''
								else null
						end
        ,[Fakturakonfiguration] = 5

	from [dw].[fact_Projekt_Kundfaktura_Analysis] f
	INNER JOIN #DrillthroughID dtd ON
				f.[FCProjectID]         = dtd.[INSIKTProjekt_FCProjectID] AND
				f.[KundfakturaID] = dtd.[Kundfaktura_KundfakturaID]

	inner join [dw].[dim_Time] Datum on [Datum].[DateID] = f.[Föfallodatum]
	inner join  [dw].[base_kund] [Kund] on [Kund].[KundID] = f.[KundID]
	inner join [dw].[base_Fakturastatus] Fakturastatus on [Fakturastatus].[FakturastatusID] = f.[FakturastatusID]








GO
