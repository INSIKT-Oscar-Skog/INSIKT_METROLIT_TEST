SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[DTD_Projektanalys_Fact Projekt Resultatsammanställning Huvudprojekt]
(
    @measureUniqueName varchar(200),
    @userID int
)
as

    -- Vilken RS-rad klickades?
    declare @ResultatsammanställningID int =
    (
        select top 1 dtd.[Resultatsammanställning_ResultatsammanställningID]
        from #DrillthroughID dtd
    )

    -- Expandera HuvudFCProjectID -> alla under-FCProjects, per vald version
    drop table if exists #Resolved
    select distinct
         [FCProjectID] = child.[FCProjectID]
        ,[FCVersionID] = dtd.[Projektplaneringsversion_FCVersionID]
    into #Resolved
    from #DrillthroughID dtd
        inner join [dw].[base_FCProject] child on
            child.[HuvudFCProjectID] = dtd.[INSIKTProjekt_FCProjectID]


    if @ResultatsammanställningID = 1   --Kontraktsvärde (huvudprojektets eget)
    begin
        select
             [Projekt] =
                case when [Projekt].[ProjektID] < 0
                        then ''
                        else [Projekt].[DisplayName]
                end
            ,[Affärsområde]         = ''
            ,[Datum]                = ''
            ,[Konto]                = ''
            ,[Leverantör]           = ''
            ,[Fakturanummer]        = ''
            ,[Beskrivning]          = 'Kontraktsumma'
            ,[Belopp]               = isnull([FCProject].[Kontraktsumma], 0)
            ,[Faktura]              = null
            ,[Fakturakonfiguration] = 5
        from [dw].[base_FCProject] [FCProject]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
        where
            [FCProject].[FCProjectID] in
                (select [INSIKTProjekt_FCProjectID] from #DrillthroughID)
    end

    if @ResultatsammanställningID = 2   --Avtalade ÄTA
    begin
        select
             [Projekt] =
                case when [Projekt].[ProjektID] < 0
                        then ''
                        else [Projekt].[DisplayName]
                end
            ,[Affärsområde]         = ''
            ,[Datum]                = ''
            ,[Konto]                = ''
            ,[Leverantör]           = ''
            ,[Fakturanummer]        = ''
            ,[Beskrivning]          = cast(äta.[Property_Nr] as varchar(50)) + ': ' + äta.[Property_Namn]
            ,[Belopp]               = äta.[Property_Avtalat]
            ,[Faktura]              = null
            ,[Fakturakonfiguration] = 5
        from [insikt].[FCObject_ÄTA] äta
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[FCProjectID] = äta.[FCProjectID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
        where
            exists
            (
                select 1
                from #Resolved r
                where r.[FCProjectID] = äta.[FCProjectID]
                  and r.[FCVersionID] = äta.[FCVersionID]
            )
            and isnull(äta.[IsDeleted], 0) = 0
            and isnull(äta.[Property_i_prognos], 0) = 1
            and isnull(äta.[Property_Avtalat], 0) <> 0
    end

    if @ResultatsammanställningID in (3, 4, 5, 8)   --Skrivbara poster
    begin
        select
             [Projekt] =
                case when [Projekt].[ProjektID] < 0
                        then ''
                        else [Projekt].[DisplayName]
                end
            ,[Affärsområde]         = ''
            ,[Datum]                = ''
            ,[Konto]                = ''
            ,[Leverantör]           = ''
            ,[Fakturanummer]        = ''
            ,[Beskrivning]          = 'Manuellt inmatat värde'
            ,[Belopp]               = rs.[RSBelopp]
            ,[Faktura]              = null
            ,[Fakturakonfiguration] = 5
        from [dw].[fact_Projekt_Resultatsammanställning] rs
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[FCProjectID] = rs.[FCProjectID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
        where
            exists
            (
                select 1
                from #Resolved r
                where r.[FCProjectID] = rs.[FCProjectID]
                  and r.[FCVersionID] = rs.[FCVersionID]
            )
            and rs.[ResultatsammanställningID] = @ResultatsammanställningID
    end

    if @ResultatsammanställningID = 7   --Prognos kostnader
    begin
        select
             [Projekt] =
                case when [Projekt].[ProjektID] < 0
                        then ''
                        else [Projekt].[DisplayName]
                end
            ,[Affärsområde] =
                case when isnull([Affärsområde].[AffärsområdeID], -1) < 0
                        then ''
                        else [Affärsområde].[DisplayName]
                end
            ,[Datum] = isnull(t.[DateName], '')
            ,[Konto] =
                case when [Konto].[KontoID] < 0
                        then ''
                        else [Konto].[DisplayName]
                end
            ,[Leverantör] =
                case when isnull([Leverantör].[LeverantörID], -1) < 0
                        then ''
                        else [Leverantör].[DisplayName]
                end
            ,[Fakturanummer] = isnull(f.[Referensnummer], '')
            ,[Beskrivning]   = 'Bokfört utfall'
            ,[Belopp] = f.[Amount]
            ,[Faktura] =
                case
                    when exists
                    (
                        select 1
                        from [INSIKT_METROLIT_SA].unit4.Documents dc
                            inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
                                da.docGuid = dc.ID
                        where da.index2 = cast(f.VOUCHER_NO as varchar(50))
                          and da.status = 'N'
                    )
                    then 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on da.docGuid = dc.ID where da.index2 = ''' + cast(f.VOUCHER_NO as varchar(50)) + ''' and da.status = ''N'''
                    else null
                end
            ,[Fakturakonfiguration] = 5
        from [dw].[fact_GeneralLedger] f
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[ProjektID] = f.[ProjektID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = f.[KontoID]
            left join [dw].[dim_Time] t on
                t.[DateID] = f.[PostingDateID]
            left join [dw].[base_Leverantör] [Leverantör] on
                [Leverantör].[LeverantörID] = f.[LeverantörID]
            left join [dw].[base_Affärsområde] [Affärsområde] on
                [Affärsområde].[AffärsområdeID] = f.[AffärsområdeID]
        where
            [FCProject].[FCProjectID] in (select [FCProjectID] from #Resolved)
            and [Konto].[Code] between 4000 and 4999

        union all

        select
             case when [Projekt].[ProjektID] < 0 then '' else [Projekt].[DisplayName] end
            ,''
            ,isnull(tp.[DateName], '')
            ,case when [Konto].[KontoID] < 0 then '' else [Konto].[DisplayName] end
            ,''
            ,''
            ,'Prognostiserad tid'
            ,p.[TBelopp]
            ,null
            ,5
        from [dw].[fact_Projekt_Prognos_Tider] p
            inner join [insikt].[FCObject_Tider] fct on
                fct.[Property_Referensnyckel] = p.[Referensnyckel]
            left join [dw].[dim_Time] tp on
                tp.[DateID] = fct.[Property_DatumID]
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = p.[KontoID]
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[FCProjectID] = p.[FCProjectID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
        where
            p.[FCProjectID] in (select [FCProjectID] from #Resolved)
    end

    if @ResultatsammanställningID = 15  --Fakturerat hittills
    begin
        select
             [Projekt] =
                case when [Projekt].[ProjektID] < 0
                        then ''
                        else [Projekt].[DisplayName]
                end
            ,[Affärsområde] =
                case when isnull([Affärsområde].[AffärsområdeID], -1) < 0
                        then ''
                        else [Affärsområde].[DisplayName]
                end
            ,[Datum] = isnull(t.[DateName], '')
            ,[Konto] =
                case when [Konto].[KontoID] < 0
                        then ''
                        else [Konto].[DisplayName]
                end
            ,[Leverantör] =
                case when isnull([Leverantör].[LeverantörID], -1) < 0
                        then ''
                        else [Leverantör].[DisplayName]
                end
            ,[Fakturanummer] = isnull(f.[Referensnummer], '')
            ,[Beskrivning]   = 'Fakturerat'
            ,[Belopp] = -f.[Amount]
            ,[Faktura] =
                case
                    when exists
                    (
                        select 1
                        from [INSIKT_METROLIT_SA].unit4.Documents dc
                            inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
                                da.docGuid = dc.ID
                        where da.index2 = cast(f.VOUCHER_NO as varchar(50))
                          and da.status = 'N'
                    )
                    then 'select dc.FileContent from [INSIKT_METROLIT_SA].unit4.Documents dc inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on da.docGuid = dc.ID where da.index2 = ''' + cast(f.VOUCHER_NO as varchar(50)) + ''' and da.status = ''N'''
                    else null
                end
            ,[Fakturakonfiguration] = 5
        from [dw].[fact_GeneralLedger] f
            inner join [dw].[base_FCProject] [FCProject] on
                [FCProject].[ProjektID] = f.[ProjektID]
            inner join [dw].[base_Projekt] [Projekt] on
                [Projekt].[ProjektID] = [FCProject].[ProjektID]
            inner join [dw].[base_Konto] [Konto] on
                [Konto].[KontoID] = f.[KontoID]
            left join [dw].[dim_Time] t on
                t.[DateID] = f.[PostingDateID]
            left join [dw].[base_Leverantör] [Leverantör] on
                [Leverantör].[LeverantörID] = f.[LeverantörID]
            left join [dw].[base_Affärsområde] [Affärsområde] on
                [Affärsområde].[AffärsområdeID] = f.[AffärsområdeID]
        where
            [FCProject].[FCProjectID] in (select [FCProjectID] from #Resolved)
            and [Konto].[Code] between 3000 and 3999
    end

GO
