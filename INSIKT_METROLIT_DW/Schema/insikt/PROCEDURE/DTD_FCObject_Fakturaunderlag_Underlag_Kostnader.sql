SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_FCObject_Fakturaunderlag_Underlag_Kostnader] (
    @ID int /* The object ID in the DW-database */
    ,@FCObjectID int /* The object ID in the SYS-database */
    ,@ElementKey nvarchar(50)
    ,@FCVersionID int
    ,@UserID int
)
as


--declare @ID int = 1244
    select
        [Datum] = t.[DateName]
        ,[Konto] = konto.[DisplayName]
        ,[Beskrivning] = kostnadsrader.[Property_Beskrivning]
        ,[Leverantör] = leverantör.[DisplayName]
        ,[Fakturanummer] = kostnadsrader.[Property_Fakturanummer]
        ,[Belopp] = kostnadsrader.[Property_Belopp]
        ,[Ej fakturerbart belopp] = kostnadsrader.[Property_Ej_fakturerbart_belopp]
        ,[Belopp att fakturera exkl arvode] = kostnadsrader.[Property_Belopp_att_fakturera_exkl_arvode]
        ,[Arvode] = kostnadsrader.[Property_Arvode]
        ,[Belopp att fakturera inkl arvode] = kostnadsrader.[Property_Belopp_att_fakturera_inkl_arvode]
        ,[Bokningsstatus] = bokningsstatus.[DisplayName]
		,[Faktura] =iif(exists(select 1 from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
									da.docGuid = dc.ID
					 where
							da.index2 =  + SUBSTRING(kostnadsrader.Property_Referensnyckel, CHARINDEX(':',kostnadsrader.Property_Referensnyckel)+1,len(kostnadsrader.Property_Referensnyckel))
							and da.status = 'N'),
						'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc
							inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
									da.docGuid = dc.ID
					  where
							da.index2 = ''' + SUBSTRING(kostnadsrader.Property_Referensnyckel, CHARINDEX(':',kostnadsrader.Property_Referensnyckel)+1,len(kostnadsrader.Property_Referensnyckel)) + ''''
							+ 'and da.status = ''N'''
							,null)
		,[Fakturakonfiguration] = 5
    from [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] kostnader
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] kostnadsrader on 
            kostnadsrader.[Property_Underlag_kostnader] = kostnader.[ID]
        inner join [dw].[dim_Time] t on 
			t.[Date] = kostnadsrader.[Property_Datum]
		inner join [dw].[base_Konto] konto on 
			konto.[KontoID] = kostnadsrader.[Property_KontoID]
		inner join [dw].[base_Leverantör] leverantör on 
			leverantör.[LeverantörID] = kostnadsrader.[Property_LeverantörID]
        inner join [dw].[base_Fakturaunderlagbokningsstatus] bokningsstatus on 
            bokningsstatus.[FakturaunderlagbokningsstatusID] = kostnadsrader.[Property_FakturaunderlagbokningstatusID]
    where
       kostnader.[ID] = @ID
        and ISNULL(kostnadsrader.[Property_Inkludera], 0) = 1
        and ISNULL(kostnadsrader.[IsDeleted], 0) = 0
    order by 
        t.[DateName]
        ,konto.[DisplayName]
        ,leverantör.[DisplayName]
        ,kostnadsrader.[Property_Fakturanummer]



GO
