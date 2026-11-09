SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
	
	CREATE procedure [insikt].[DTD_FCObject_Fakturaunderlag] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@ElementKey nvarchar(50),
		@FCVersionID int,
		@UserID int
	)
	as	
	--declare @ID int = 20
	
	
	select
		[Beskrivning] = 'Sammanställning av fakturaunderlag'
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = NULL --cast(f.Property_Nr as int)
	from [insikt].[FCObject_Fakturaunderlag] f
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = f.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where 
		f.[ID] = @ID
        --Denna del kan justeras efter INSIKT kommer med uppdatering så vi kan identifiera vilka rader som kommer från anpassad export
		and doc.[Name] like CAST(f.[Property_Nr] as nvarchar(50)) + ' - ' + f.[Property_Namn] + ' - ' + 'Fakturaunderlag' + '%'
		and doc.[FileType] = '.pdf'

    union all

	--Bifogade filer på fakturaunderlag (Förutom genererade fakturaunderlag)
	select
		[Beskrivning] = 'Fakturaunderlag'
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = NULL --cast(f.Property_Nr as int)
		-- select * 
	from [insikt].[FCObject_Fakturaunderlag] f
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = f.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where 
        f.[ID] = @ID
        --Denna del kan justeras efter INSIKT kommer med uppdatering så vi kan identifiera vilka rader som kommer från anpassad export
		and doc.[Name] not like CAST(f.[Property_Nr] as nvarchar(50)) + ' - ' + f.[Property_Namn] + ' - ' + 'Fakturaunderlag' + '%'
		and doc.[FileType] = '.pdf'

    union all

    --Bifogade filer på fakturaunderlagsrader
	select
		[Beskrivning] = ISNULL(fRad.[Property_Beskrivning], '')
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlag] f
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
			fRad.[Property_Fakturaunderlag] = f.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fRad.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where 
        f.[ID] = @ID
		and 
		(
			ISNULL(fRad.[IsDeleted], 0) = 0
		)
		and doc.[FileType] = '.pdf'

    union all

	--Bilagor leverantörsfakturor på kostnadsrader
	select distinct
		[Beskrivning] = ISNULL(fkRad.[Property_Beskrivning], '')
		,[Namn] = (select 
							dc.[fileName]
						from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
								 da.docGuid = dc.ID
						where 
							da.index2 = SUBSTRING(fkRad.Property_Referensnyckel, CHARINDEX(':',fkRad.Property_Referensnyckel)+1,len(fkRad.Property_Referensnyckel))
							and da.status = 'N')
		,[Faktura] = 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
									da.docGuid = dc.ID
					  where
							da.index2 = ''' + SUBSTRING(fkRad.Property_Referensnyckel, CHARINDEX(':',fkRad.Property_Referensnyckel)+1,len(fkRad.Property_Referensnyckel)) + ''''
							+ 'and da.status = ''N'''
		,[Fakturakonfiguration] = 5 
		,[Inkluderad] = 
					iif( (select 
							DATALENGTH(dc.FileContent) 
						from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
								 da.docGuid = dc.ID
						where 
							da.index2 = SUBSTRING(fkRad.Property_Referensnyckel, CHARINDEX(':',fkRad.Property_Referensnyckel)+1,len(fkRad.Property_Referensnyckel))
							and da.status = 'N') > 10485760 ,'Ja (Filen är mindre än 10 MB)','Nej (Filen är större än 10 MB)')
		
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		inner join [insikt].[FCObject_Fakturaunderlag] f on 
			f.[ID] = fRad.[Property_Fakturaunderlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] fk on 
			fk.[FCObjectID] = fRad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] fkRad on 
			fkRad.[Property_Underlag_kostnader] = fk.[ID]

	where
		f.[ID] = @ID
		and fkRad.[Property_Inkludera] = 1
		and 
		(
			ISNULL(fRad.[IsDeleted], 0) = 0
			and ISNULL(fkRad.[IsDeleted], 0) = 0
		)	
  	
	--Bilagor kostnader
	union all
	select
		[Beskrivning] = ISNULL(fk.[Property_Beskrivning], '')
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5  
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		inner join [insikt].[FCObject_Fakturaunderlag] f on 
			f.[ID] = fRad.[Property_Fakturaunderlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] fk on 
			fk.[FCObjectID] = fRad.[Property_Underlag]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fk.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		f.[ID] = @ID
		and 
		(
			ISNULL(fRad.[IsDeleted], 0) = 0
		)
		and doc.[FileType] = '.pdf'

    union all
    
    --Bilagor kostnadsrader
	select
		[Beskrivning] = ISNULL(fkRad.[Property_Beskrivning], '')
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5  
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		inner join [insikt].[FCObject_Fakturaunderlag] f on 
			f.[ID] = fRad.[Property_Fakturaunderlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] ft on 
			ft.[FCObjectID] = fRad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] fkRad on 
			fkRad.[Property_Underlag_kostnader] = ft.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fkRad.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		f.[ID] = @ID
		and fkRad.[Property_Inkludera] = 1	
		and 
		(
			ISNULL(fRad.[IsDeleted], 0) = 0
			and ISNULL(fkRad.[IsDeleted], 0) = 0
		)
		and doc.[FileType] = '.pdf'

    union all

	--Bilagor timmar
	select
		[Beskrivning] = ISNULL(ft.[Property_Beskrivning], '')
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5  
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		inner join [insikt].[FCObject_Fakturaunderlag] f on 
			f.[ID] = fRad.[Property_Fakturaunderlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft on 
			ft.[FCObjectID] = fRad.[Property_Underlag]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = ft.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		f.[ID] = @ID
		and 
		(
			ISNULL(fRad.[IsDeleted], 0) = 0
		)
		and doc.[FileType] = '.pdf'

	union all

	--Bilagor timmar rader
	select
		[Beskrivning] = CONVERT(nvarchar(50), ftrad.[Property_Datum], 121) + ' - ' + anställd.[DisplayName]
		,[Namn] = doc.[Name]
		,[Faktura] = 'select [Data] from [INSIKT_METROLIT_SYS].[dbo].[DocumentData] where [ID] = ' + CAST(docData.[ID] as nvarchar(50))
		,[Fakturakonfiguration] = 5  
		,[Inkluderad] = 
			case when DATALENGTH(docData.[Data]) > 10485760
				 then 'Nej (Filen är större än 10 MB)'
				 else 'Ja (Filen är mindre än 10 MB)'
			end
		,[Dummy] = null
	from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		inner join [insikt].[FCObject_Fakturaunderlag] f on 
			f.[ID] = fRad.[Property_Fakturaunderlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft on 
			ft.[FCObjectID] = fRad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tidrader] ftRad on 
			ftRad.[Property_Underlag_tid] = ft.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = ftRad.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
		inner join [dw].[base_Anställd] anställd on 
			anställd.[AnställdID] = ftRad.[Property_AnställdID]
	where
		f.[ID] = @ID
		and ftRad.[Property_Inkludera] = 1
		and 
		(
			ISNULL(ftRad.[IsDeleted], 0) = 0
		)
		and doc.[FileType] = '.pdf'




GO
