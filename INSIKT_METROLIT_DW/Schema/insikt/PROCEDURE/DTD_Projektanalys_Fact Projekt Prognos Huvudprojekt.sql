SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_Projektanalys_Fact Projekt Prognos Huvudprojekt]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	
    -- Expandera drillthrough-nycklarna till detaljnivå:
    --   HuvudFCProjectID -> alla under-FCProjects
    --   995 ska INTE ge detaljrader -> filtreras bort, matchar inget
    drop table if exists #Resolved
    select distinct
        [FCProjectID] = child.[FCProjectID]
        ,[KontoID]    = dtd.[Projektkonto_KontoID]
    into #Resolved
    from #DrillthroughID dtd
        inner join [dw].[base_FCProject] child on
            child.[HuvudFCProjectID] = dtd.[INSIKTProjekt_FCProjectID]
    where dtd.[Projektkonto_KontoID] <> 995




    if @measureUniqueName = '[Measures].[Bokfört Totalt - HP]'
    begin
        select
            [Projekt] = case when [Projekt].[ProjektID] < 0 then '' else [Projekt].[DisplayName] end
            ,[Affärsområde] = case when [Affärsområde].[AffärsområdeID] < 0 then '' else [Affärsområde].[DisplayName] end
            ,[Datum] = t.[DateName]
            ,[Konto] = case when [Konto].[KontoID] < 0 then '' else [Konto].[DisplayName] end
            ,[Leverantör] = case when [Leverantör].[LeverantörID] < 0 then '' else [Leverantör].[DisplayName] end
            ,[Fakturanummer] = f.[Referensnummer]
            ,[Belopp] = f.[Amount]
            ,[Faktura] = case 
                            when exists (
                                select 1 
                                from [INSIKT_METROLIT_SA].unit4.Documents dc
                                inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on da.docGuid = dc.ID
                                where da.index2 = CAST(f.VOUCHER_NO as varchar(50)) and da.status = 'N'
                            )
                            then 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on da.docGuid = dc.ID where da.index2 = ''' + CAST(f.VOUCHER_NO as varchar(50)) + ''' and da.status = ''N'''
                            else null
                        end
            ,[Fakturakonfiguration] = 5
        from [dw].[fact_GeneralLedger] f
            inner join [dw].[dim_Time] t on
                t.[DateID] = f.[PostingDateID]
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = f.[KontoID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = f.[ProjektID]
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[ProjektID] = [Projekt].[ProjektID]
            inner join [dw].[base_Leverantör] [Leverantör] on
                [Leverantör].[LeverantörID] = f.[LeverantörID]
            inner join [dw].[base_Affärsområde] [Affärsområde] on
                [Affärsområde].[AffärsområdeID] = f.[AffärsområdeID]
            inner join #Resolved r on
                r.[FCProjectID] = [FCProject].[FCProjectID]
                and r.[KontoID] = f.[KontoID]

        union all

        select
            [Projekt] = case when [Projekt].[ProjektID] < 0 then '' else [Projekt].[DisplayName] end
            ,[Affärsområde] = ''
            ,[Datum] = isnull(tp.[DateName], '')
            ,[Konto] = case when [Konto].[KontoID] < 0 then '' else [Konto].[DisplayName] end
            ,[Leverantör] = ''
            ,[Fakturanummer] = ''
            ,[Belopp] = p.[TBelopp]
            ,[Faktura] = ''
            ,[Fakturakonfiguration] = 5
        from [dw].[fact_Projekt_Prognos_Tider] p
            inner join [insikt].[FCObject_Tider] fct on
                fct.[Property_Referensnyckel] = p.[Referensnyckel]
            inner join [dw].[dim_Time] tp on
                tp.[DateID] = fct.[Property_DatumID]
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = p.[KontoID]
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[FCProjectID] = p.[FCProjectID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
            inner join #Resolved r on
                r.[FCProjectID] = [FCProject].[FCProjectID]
                and r.[KontoID] = p.[KontoID]
    end
    else
    begin
        SELECT 
            'Visa detaljer ej konfigurerat' AS Message
    end


GO
