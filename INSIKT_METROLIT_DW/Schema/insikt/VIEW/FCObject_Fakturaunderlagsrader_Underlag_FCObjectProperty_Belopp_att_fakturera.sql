SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE view [insikt].[FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Belopp_att_fakturera] as
(

	select
		[FCObjectID] = kostnader.[FCObjectID]
		,[FakturaunderlagtypID] = 1 --Underlag kostnader
		,[Property_Belopp_att_fakturera] = ISNULL(kostnader.[Property_Belopp_att_fakturera_inkl_arvode], 0)
	from [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] kostnader

	union all

	select
		[FCObjectID] = tid.[FCObjectID]
		,[FakturaunderlagtypID] = 2 --Underlag tid
		,[Property_Belopp_att_fakturera] = ISNULL(tid.[Property_Belopp_att_fakturera], 0)
	from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] tid

	union all

	select
		[FCObjectID] = äta.[FCObjectID]
		,[FakturaunderlagtypID] = 3 -- ÄTA
		,[Property_Belopp_att_fakturera] = --ISNULL(äta.[Property_Debiterbart_belopp], 0)
							IIF(NULLIF(äta.Property_Avtalat,0) is not null, äta.Property_Avtalat, (ISNULL(äta.[Property_Debiterbart_belopp], 0)))
	from [insikt].[FCObject_ÄTA] äta
		left join insikt.FCProject_Versions fcv on
			fcv.FCVersionID = äta.FCVersionID
			and fcv.FCProjectID = äta.FCProjectID
		where äta.Property_Ekonomistatus <> 8 and fcv.FCVersionID is not null
	--union all
	--select
	--	[FCObjectID] = ätaDelfaktura.[FCObjectID]
	--	,[FakturaunderlagtypID] = 3 -- ÄTA
	--	,[Property_Belopp_att_fakturera]
	--from
	--	[insikt].[FCObject_fakturaunderlagsrader_Underlag_FCObjectProperty_ÄTA_Delfakturerad] ätaDelfaktura
	--where ätaDelfaktura.Kopplad = 0
	
	union all
	
	select
		[FCObjectID] = betalplan.[FCObjectID]
		,[FakturaunderlagtypID] = 4 --Lyftplan
		,[Property_Belopp_att_fakturera] = ISNULL(betalplan.[FaktureratBelopp], 0)
	from [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] betalplan

	union all
	select
		[FCObjectID] = ROT.[FCObjectID]
		,[FakturaunderlagtypID] = 5 --ROT
		,[Property_Belopp_att_fakturera] = ISNULL(ROT.[Property_Fakturans_bruttobelopp], 0)
	from [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ROT


)




GO
