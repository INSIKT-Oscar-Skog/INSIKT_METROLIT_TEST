SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


















CREATE view [insikt].[FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag] as
(

	select
		[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.[Property_Namn]
		,[Sortering] = f.[Property_Nr]
		,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --Underlag (Kostnader)
		,[Kopplad] = IIF(fRader.[ID] is not null, 1, 0)
		,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
	from [INSIKT_METROLIT_DW].[insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] f
		inner join [dw].[base_Fakturaunderlagtyp] typ on 
			typ.[FakturaunderlagtypID] = 1 --Underlag (Kostnader)
		left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
			fRader.[Property_Underlag] = f.[FCObjectID]
	where
		(
			(
				f.[Property_FakturaunderlagstatusID] <> 1 --Öppen
				and fRader.[ID] is null
			)
			or
			(
				fRader.[ID] is not null
			)
		)
	
	union all

	select
		[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.[Property_Namn]
		,[Sortering] = f.[Property_Nr]
		,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --Underlag (Tid)
		,[Kopplad] = IIF(fRader.[ID] is not null, 1, 0)
		,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
	from [INSIKT_METROLIT_DW].[insikt].[FCObject_Fakturaunderlag_Underlag_Tid] f
		inner join [dw].[base_Fakturaunderlagtyp] typ on 
			typ.[FakturaunderlagtypID] = 2 --Underlag (Tid)
		left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
			fRader.[Property_Underlag] = f.[FCObjectID]
	where
		(	
			(
				f.[Property_FakturaunderlagstatusID] <> 1 --Öppen
				and fRader.[ID] is null
			)
			or
			(
				fRader.[ID] is not null
			)
		)		

	union all

	select
		[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.Property_Nr + ' - ' +  f.[Property_Namn]
		,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[CreatedDate])
		,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --ÄTA
		,[Kopplad] = IIF(fRader.[ID] is not null, 1, 0)-- Ändrat tillbaka. Men den här måste vi fundera på om en äta kan vara kopplad till flera fakturor.
		,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
	from [INSIKT_METROLIT_DW].[insikt].[FCObject_ÄTA] f
		left join insikt.FCproject_Versions FCVersions on
			FCVersions.FCProjectID = f.FCProjectID
			and FCVersions.FCVersionID = f.FCVersionID
		inner join [dw].[base_Fakturaunderlagtyp] typ on 
			typ.[FakturaunderlagtypID] = 3 --ÄTA
		left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
			fRader.[Property_Underlag] = f.[FCObjectID]
	where
		f.[Property_Ekonomistatus] not in (1, 2, 5, 7,8,9) and FCVersions.FCVersionID is not null and
		(	
			(
				--f.[Property_Ekonomistatus] not in (1, 2, 5, 7,8,9) -- tagit bort 8 här nu för äta logiken (delfakturerad)
				 fRader.[ID] is null
			)
			or
			(
				fRader.[ID] is not null
			)
		)		
	
	union all
	select 
	[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.Property_Nr + ' - ' + f.[Property_Namn] + '  (Delfakturering)'
		,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[CreatedDate])
		,[FakturaunderlagtypID] = 3 --ÄTA
		,[Kopplad] = 0 -- Ändrat tillbaka. Men den här måste vi fundera på om en äta kan vara kopplad till flera fakturor.
		,[KoppladRad_FCObjectID] = null
	from
		[insikt].[FCObject_ÄTA] f
		left join insikt.FCproject_Versions FCVersions on
			FCVersions.FCProjectID = f.FCProjectID
			and FCVersions.FCVersionID = f.FCVersionID

		
		--inner join [insikt].[FCObject_fakturaunderlagsrader_Underlag_FCObjectProperty_ÄTA_Delfakturerad] ätaDel on
		--	ätaDel.FCObjectID_Parent = f.FCObjectID
	--inner join insikt.FCObject_ÄTA_rader ätaRad on
	--		ätaRad.Property_ÄTA = äta.ID
	--left join insikt.FCObject_Fakturaunderlagsrader fkRader on
	--	fkRader.Property_underlagsrad = ätaRad.FCObjectID
	where
		f.Property_Ekonomistatus = 8
		and FCVersions.FCVersionID is not null
		--and ätaDel.Kopplad = 0

	--select
	--	[FCProjectID] = f.[FCProjectID]
	--	,[FCObjectID] = f.[FCObjectID]
	--	,[Underlag] = f.[Property_Namn]
	--	,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[CreatedDate])
	--	,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --ÄTA
	--	,[Kopplad] = 0 
	--	,[KoppladRad_FCObjectID] = null
	--from [INSIKT_METROLIT_DW].[insikt].[FCObject_ÄTA] f
	--	inner join [dw].[base_Fakturaunderlagtyp] typ on 
	--		typ.[FakturaunderlagtypID] = 3 --ÄTA
	--	--left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
	--	--	fRader.[Property_Underlag] = f.[FCObjectID]
	--where
	--			f.[Property_Ekonomistatus] = 8 
	--
	union all

	select
		[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.[Namn]
		,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[Datum])
		,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --Lyftplan
		,[Kopplad] = IIF(fRader.[ID] is not null, 1, 0)
		,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
		-- select * 
	from [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] f
		inner join [dw].[base_Fakturaunderlagtyp] typ on 
			typ.[FakturaunderlagtypID] = 4 --Lyftplan
		left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
			fRader.[Property_Underlag] = f.[FCObjectID]
	where
		(	
			(
				f.[FakturaunderlagstatusID] <> 1 --Öppen
				and fRader.[ID] is null
			)
			or
			(
				fRader.[ID] is not null
			)
		)

	union all

	select
		[FCProjectID] = f.[FCProjectID]
		,[FCObjectID] = f.[FCObjectID]
		,[Underlag] = f.[Property_Namn_1]
		,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[CreatedDate])
		,[FakturaunderlagtypID] = typ.[FakturaunderlagtypID] --ROT
		,[Kopplad] = IIF(fRader.[ID] is not null, 1, 0)
		,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
		-- select * 
	from [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] f
		inner join [dw].[base_Fakturaunderlagtyp] typ on 
			typ.[FakturaunderlagtypID] = 5 --ROT
		left join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
			fRader.[Property_Underlag] = f.[FCObjectID]
	where
		(	
			(
				isnull(f.[Property_Klar],0) <> 0 -- dvs alla som är stängda
				and fRader.[ID] is null
			)
			or
			(
				fRader.[ID] is not null
			)
		)

	

	--union all
	-- manuella rader.
	--select
	--	[FCProjectID] = fRader.[FCProjectID]
	--	,[FCObjectID] = fRader.[FCObjectID]
	--	,[Underlag] = frader.Property_Beskrivning
	--	,[Sortering] = ROW_NUMBER () over (partition by f.[FCProjectID] order by f.[CreatedDate])
	--	,[FakturaunderlagtypID] = frader.Property_FakturaunderlagtypID 
	--	,[Kopplad] = 0
	--	,[KoppladRad_FCObjectID] = fRader.[FCObjectID]
	--	-- select * 
	--from [insikt].[FCObject_Fakturaunderlag] f
	--	inner join [insikt].[FCObject_Fakturaunderlagsrader] fRader on 
	--		fRader.[Property_Fakturaunderlag] = f.[ID]
	--where
	--	(	
	--		frader.Property_FakturaunderlagtypID = 100 and
	--			fRader.[ID] is not null
	--		
	--	)
	--

)




GO
