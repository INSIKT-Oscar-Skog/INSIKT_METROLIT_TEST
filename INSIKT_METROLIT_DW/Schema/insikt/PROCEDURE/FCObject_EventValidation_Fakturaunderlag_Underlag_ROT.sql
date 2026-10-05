SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ROT
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 29
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlag_Underlag_ROT]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Namn_1 nvarchar(3000) = NULL
    ,@Namn_2 nvarchar(3000) = NULL
    ,@Personnummer_1 nvarchar(3000) = NULL
    ,@Personnummer_2 nvarchar(3000) = NULL
    ,@Fastighetsbeteckning nvarchar(3000) = NULL
    ,@Lägenhetsnummer nvarchar(3000) = NULL
    ,@Beskrivning nvarchar(3000) = NULL
    ,@Timmar_Bygg_Platssättning float = NULL
    ,@Matrialkostnad_Bygg_Platssättning float = NULL
    ,@Timmar_El float = NULL
    ,@Matrialkostnad_El float = NULL
    ,@Timmar_Glas_Plåt float = NULL
    ,@Matrialkostnad_Glas_Plåt float = NULL
    ,@Timmar_Mark_Dränering float = NULL
    ,@Matrialkostnad_Mark_Dränering float = NULL
    ,@Timmar_Murning float = NULL
    ,@Matrialkostnad_Murning float = NULL
    ,@Timmar_Målning_Tapetsering float = NULL
    ,@Matrialkostnad_Målning_Tapetsering float = NULL
    ,@Timmar_VVS float = NULL
    ,@Matrialkostnad_VVS float = NULL
    ,@Arbetskostnad_Totalt_Arbetade_Timmar float = NULL
    ,@Övrig_Kostnad float = NULL
    ,@Matrialkostnad_Totalt float = NULL
    ,@Arbetade_Timmar_Totalt float = NULL
    ,@Betalt_belopp float = NULL
    ,@Begärt_belopp float = NULL
    ,@Fakturans_bruttobelopp float = NULL
    ,@Klar bit = NULL
    ,@Kontroll float = NULL
    ,@BRF_Orgnr nvarchar(3000) = NULL,
	@ParentEventID int = null
)
as
  
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
  
  
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    declare @LogDescription nvarchar(max)
    select @LogDescription =
        '@EventName = ''' + @EventName + ''''
        + iif(@ID is null, N'', N', @ID = ' + cast(@ID as nvarchar(max)))
        + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + cast(@FCObjectID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Namn_1 is null, N'', N', @Namn_1 = ' + '''' + cast(@Namn_1 as nvarchar(max)) + '''')
        + iif(@Namn_2 is null, N'', N', @Namn_2 = ' + '''' + cast(@Namn_2 as nvarchar(max)) + '''')
        + iif(@Personnummer_1 is null, N'', N', @Personnummer_1 = ' + '''' + cast(@Personnummer_1 as nvarchar(max)) + '''')
        + iif(@Personnummer_2 is null, N'', N', @Personnummer_2 = ' + '''' + cast(@Personnummer_2 as nvarchar(max)) + '''')
        + iif(@Fastighetsbeteckning is null, N'', N', @Fastighetsbeteckning = ' + '''' + cast(@Fastighetsbeteckning as nvarchar(max)) + '''')
        + iif(@Lägenhetsnummer is null, N'', N', @Lägenhetsnummer = ' + '''' + cast(@Lägenhetsnummer as nvarchar(max)) + '''')
        + iif(@Beskrivning is null, N'', N', @Beskrivning = ' + '''' + cast(@Beskrivning as nvarchar(max)) + '''')
        + iif(@Timmar_Bygg_Platssättning is null, N'', N', @Timmar_Bygg_Platssättning = ' + cast(@Timmar_Bygg_Platssättning as nvarchar(max)))
        + iif(@Matrialkostnad_Bygg_Platssättning is null, N'', N', @Matrialkostnad_Bygg_Platssättning = ' + cast(@Matrialkostnad_Bygg_Platssättning as nvarchar(max)))
        + iif(@Timmar_El is null, N'', N', @Timmar_El = ' + cast(@Timmar_El as nvarchar(max)))
        + iif(@Matrialkostnad_El is null, N'', N', @Matrialkostnad_El = ' + cast(@Matrialkostnad_El as nvarchar(max)))
        + iif(@Timmar_Glas_Plåt is null, N'', N', @Timmar_Glas_Plåt = ' + cast(@Timmar_Glas_Plåt as nvarchar(max)))
        + iif(@Matrialkostnad_Glas_Plåt is null, N'', N', @Matrialkostnad_Glas_Plåt = ' + cast(@Matrialkostnad_Glas_Plåt as nvarchar(max)))
        + iif(@Timmar_Mark_Dränering is null, N'', N', @Timmar_Mark_Dränering = ' + cast(@Timmar_Mark_Dränering as nvarchar(max)))
        + iif(@Matrialkostnad_Mark_Dränering is null, N'', N', @Matrialkostnad_Mark_Dränering = ' + cast(@Matrialkostnad_Mark_Dränering as nvarchar(max)))
        + iif(@Timmar_Murning is null, N'', N', @Timmar_Murning = ' + cast(@Timmar_Murning as nvarchar(max)))
        + iif(@Matrialkostnad_Murning is null, N'', N', @Matrialkostnad_Murning = ' + cast(@Matrialkostnad_Murning as nvarchar(max)))
        + iif(@Timmar_Målning_Tapetsering is null, N'', N', @Timmar_Målning_Tapetsering = ' + cast(@Timmar_Målning_Tapetsering as nvarchar(max)))
        + iif(@Matrialkostnad_Målning_Tapetsering is null, N'', N', @Matrialkostnad_Målning_Tapetsering = ' + cast(@Matrialkostnad_Målning_Tapetsering as nvarchar(max)))
        + iif(@Timmar_VVS is null, N'', N', @Timmar_VVS = ' + cast(@Timmar_VVS as nvarchar(max)))
        + iif(@Matrialkostnad_VVS is null, N'', N', @Matrialkostnad_VVS = ' + cast(@Matrialkostnad_VVS as nvarchar(max)))
        + iif(@Arbetskostnad_Totalt_Arbetade_Timmar is null, N'', N', @Arbetskostnad_Totalt_Arbetade_Timmar = ' + cast(@Arbetskostnad_Totalt_Arbetade_Timmar as nvarchar(max)))
        + iif(@Övrig_Kostnad is null, N'', N', @Övrig_Kostnad = ' + cast(@Övrig_Kostnad as nvarchar(max)))
        + iif(@Matrialkostnad_Totalt is null, N'', N', @Matrialkostnad_Totalt = ' + cast(@Matrialkostnad_Totalt as nvarchar(max)))
        + iif(@Arbetade_Timmar_Totalt is null, N'', N', @Arbetade_Timmar_Totalt = ' + cast(@Arbetade_Timmar_Totalt as nvarchar(max)))
        + iif(@Betalt_belopp is null, N'', N', @Betalt_belopp = ' + cast(@Betalt_belopp as nvarchar(max)))
        + iif(@Begärt_belopp is null, N'', N', @Begärt_belopp = ' + cast(@Begärt_belopp as nvarchar(max)))
        + iif(@Fakturans_bruttobelopp is null, N'', N', @Fakturans_bruttobelopp = ' + cast(@Fakturans_bruttobelopp as nvarchar(max)))
        + iif(@Klar is null, N'', N', @Klar = ' + cast(@Klar as nvarchar(max)))
        + iif(@Kontroll is null, N'', N', @Kontroll = ' + cast(@Kontroll as nvarchar(max)))
        + iif(@BRF_Orgnr is null, N'', N', @BRF_Orgnr = ' + '''' + cast(@BRF_Orgnr as nvarchar(max)) + '''')
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ROT'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'
  
      
    if @EventName like '%ing'
        begin
            --
            -- Chaging
            --
            print 'FCObject is about to be changed (or created)'

            if exists
            (
                select 1
                from
                (
                    values
                        (298, 347), -- Bygg platssättning
                        (300, 348), -- El
                        (302, 349), -- Glas/Plåt
                        (304, 350), -- Mark/Dränering
                        (306, 351), -- Murning
                        (308, 352), -- Målning/Tapetsering
                        (310, 353) -- VVS
                ) as PropertyPair (TimprisPropertyID, MaterialkostnadPropertyID)
                left join #objectPropertyValues as Timpris
                    on Timpris.FCObjectPropertyID = PropertyPair.TimprisPropertyID
                left join #objectPropertyValues as Arbetskostnad
                    on Arbetskostnad.FCObjectPropertyID = PropertyPair.MaterialkostnadPropertyID
                where
                    (Timpris.ValueNumeric IS NULL AND Arbetskostnad.ValueNumeric IS NOT NULL)
                    or
                    (Timpris.ValueNumeric IS NOT NULL AND Arbetskostnad.ValueNumeric IS NULL)
            )
            begin
                set @Status = -1
                set @Message = 'Värde finns för antingen timmar eller arbetskostnad, men saknas för den andra.'
            end
 
        end
    else if @EventName like '%ed'
        begin
            --
            -- Changed
            --
            print 'FCObject is changed (or created)'

			update t
				set		[Property_Arbetskostnad_Totalt_Arbetade_Timmar] =
						isnull(Property_Timpris_Bygg,0)
					+	isnull(Property_Timpris_El,0)   
					+	isnull(Property_Timpris_GlasPlåt,0) 
					+	isnull(Property_Timpris_MarkDränering,0) 
					+   isnull(Property_Timpris_Murning,0) 
					+   isnull(Property_Timpris_MålningTapetsering,0) 
					+   isnull(Property_Timpris_VVS,0),

					[Property_Arbetskostnad_Totalt_Arbetade_Timmar_Exkl_Moms] = 
						(isnull(Property_Timpris_Bygg,0)
					+	isnull(Property_Timpris_El,0)   
					+	isnull(Property_Timpris_GlasPlåt,0) 
					+	isnull(Property_Timpris_MarkDränering,0) 
					+   isnull(Property_Timpris_Murning,0) 
					+   isnull(Property_Timpris_MålningTapetsering,0) 
					+   isnull(Property_Timpris_VVS,0))/1.25
			from
                insikt.FCObject_Fakturaunderlag_Underlag_ROT t
            where 
                t.FCObjectID = @FCObjectID

			-- Rotavdraget fungerar inte så jag la in den här nu bc\triandori
			update t
				set Property_Rotavdrag = 0.3
			from
                insikt.FCObject_Fakturaunderlag_Underlag_ROT t
            where 
                t.FCObjectID = @FCObjectID


			-- Ska vi beräkna fakturans bruttobelopp också?

            




            update t
            set
                -- Summera matrialkostnad
                [Property_Matrialkostnad_Totalt] = 
                    (isnull(t.[Property_Matrialkostnad_Bygg_Platssättning],(0))
                    +isnull(t.[Property_Matrialkostnad_El],(0))
                    +isnull(t.[Property_Matrialkostnad_Glas_Plåt],(0))
                    +isnull(t.[Property_Matrialkostnad_Mark_Dränering],(0))
                    +isnull(t.[Property_Matrialkostnad_Murning],(0))
                    +isnull(t.[Property_Matrialkostnad_Målning_Tapetsering],(0))
                    +isnull(t.[Property_Matrialkostnad_VVS],(0)))

				, [Property_Matrialkostnad_Totalt_Exkl_Moms] = 
                    (isnull(t.[Property_Matrialkostnad_Bygg_Platssättning],(0))
                    +isnull(t.[Property_Matrialkostnad_El],(0))
                    +isnull(t.[Property_Matrialkostnad_Glas_Plåt],(0))
                    +isnull(t.[Property_Matrialkostnad_Mark_Dränering],(0))
                    +isnull(t.[Property_Matrialkostnad_Murning],(0))
                    +isnull(t.[Property_Matrialkostnad_Målning_Tapetsering],(0))
                    +isnull(t.[Property_Matrialkostnad_VVS],(0)))/1.25
                -- Summera arbetade timmar
                ,[Property_Arbetade_Timmar_Totalt] = 
                    (isnull(t.[Property_Timmar_Bygg_Platssättning],(0))
                    +isnull(t.[Property_Timmar_El],(0))
                    +isnull(t.[Property_Timmar_Glas_Plåt],(0))
                    +isnull(t.[Property_Timmar_Mark_Dränering],(0))
                    +isnull(t.[Property_Timmar_Murning],(0))
                    +isnull(t.[Property_Timmar_Målning_Tapetsering],(0))
                    +isnull(t.[Property_Timmar_VVS],(0)))
                -- Beräkna betalt belopp
                ,[Property_Betalt_belopp] = 
                    (isnull(t.[Property_Arbetskostnad_Totalt_Arbetade_Timmar],(0))
                    *((1)-isnull(t.[Property_Rotavdrag],(0))))
                -- Beräkna begärt belopp
                ,[Property_Begärt_belopp] = 
                    (isnull(t.[Property_Arbetskostnad_Totalt_Arbetade_Timmar],(0))
                    *isnull(t.[Property_Rotavdrag],(0)))
                -- Kontrollberäkning
                ,[Property_Kontroll] = 
                    (isnull(t.[Property_Fakturans_bruttobelopp],(0))
                    -((isnull(t.[Property_Matrialkostnad_Bygg_Platssättning],(0))
                    +isnull(t.[Property_Matrialkostnad_El],(0))
                    +isnull(t.[Property_Matrialkostnad_Glas_Plåt],(0))
                    +isnull(t.[Property_Matrialkostnad_Mark_Dränering],(0))
                    +isnull(t.[Property_Matrialkostnad_Murning],(0))
                    +isnull(t.[Property_Matrialkostnad_Målning_Tapetsering],(0))
                    +isnull(t.[Property_Matrialkostnad_VVS],(0))
                    +isnull(t.[Property_Övrig_Kostnad],(0))
                    +isnull(t.[Property_Arbetskostnad_Totalt_Arbetade_Timmar],(0)))))
                ,[Property_Avstämningsbelopp] = 
                    (isnull(t.[Property_Fakturans_bruttobelopp],(0))
                    -(isnull(t.[Property_Arbetskostnad_Totalt_Arbetade_Timmar],(0))*isnull(t.[Property_Rotavdrag],(0))))
				-- select * 
            from 
                insikt.FCObject_Fakturaunderlag_Underlag_ROT t
            where 
                t.FCObjectID = @FCObjectID


            -----------------------------------------------------------------------------------------------------------
            -- Kör ETL för att göra beräkningar och skicka tillbaka dessa värden till FCObject_Fakturaunderlag_Underlag_ROT
            -----------------------------------------------------------------------------------------------------------
            --exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_ROT]
            --    @FCProjectID = @ElementKey -- Här används ElementKey för att skicka FCProjectID
            --    ,@Type = 'Incremental'
        end

    SELECT
        Status = @Status
        ,Message = @Message
  
    exec app.LogEventStop @EventIDStack = @EventIDStack out
    --------------------------------------------------------------------------
    -- Stop
    --------------------------------------------------------------------------
end try
begin catch
    --
    -- Roll back any transactions and log errors
    --
    if @TranCount = 0 and @@trancount > 0 rollback tran
    exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
    exec app.ReThrowError
end catch
  


GO
