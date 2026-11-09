SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_FCObject_Kostnader] (
		@ID int
		,@UserID int
	)
	as
		select
            [Datum] = [kostnader].[Property_DatumID]
            ,[Bokningsstatus] = [kostnader].[Property_Bokningsstatus]
            ,[LeverantörID] = [leverantör].[DisplayName]
            ,[Leverantörsnummer] = [kostnader].[Property_Leverantörsnummer]
            ,[Fakturanummer] = [kostnader].[Property_Fakturanummer]
            ,[FakturaunderlagID] = [kostnader].[Property_FakturaunderlagID]
            ,[Summa] = [kostnader].[Property_Summa]
            ,[ÄTA_Lista] = [kostnader].[Property_ÄTA_Lista]
            ,[Arvode] = [kostnader].[Property_Arvode]
            ,[Belopp] = [kostnader].[Property_Belopp]
            ,[KontoID] = [konto].[DisplayName]
            ,[Faktura] = iif(exists(select 1 from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
									da.docGuid = dc.ID
					  where
							da.index2 =  + SUBSTRING(kostnader.Property_Referensnyckel, CHARINDEX(':',kostnader.Property_Referensnyckel)+1,len(kostnader.Property_Referensnyckel))
							and da.status = 'N')
							,('select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
									da.docGuid = dc.ID
					  where
							da.index2 = ''' + SUBSTRING(kostnader.Property_Referensnyckel, CHARINDEX(':',kostnader.Property_Referensnyckel)+1,len(kostnader.Property_Referensnyckel)) + ''''
							+ 'and da.status = ''N'''),null)
		    ,[Fakturakonfiguration] = 5
        -- select *
		from [insikt].[FCObject_Kostnader] kostnader
            inner join dw.base_Leverantör leverantör on
                kostnader.Property_LeverantörID = leverantör.LeverantörID
            inner join dw.base_Konto konto on
                kostnader.Property_KontoID = konto.KontoID

		where ID = @ID

GO
