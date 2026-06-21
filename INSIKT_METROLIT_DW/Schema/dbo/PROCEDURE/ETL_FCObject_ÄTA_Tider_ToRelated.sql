SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_ÄTA_Tider_ToRelated]
(
   @Type nvarchar(4000) = null
   ,@ParamList nvarchar(4000) = null
   ,@ParentEventID int = null
   ,@ObjectReferenceID int = null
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
   exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
           ,@EventObject = @ProcName
           ,@EventTitle = 'ETL_FCObject_ÄTA_Tider_ToRelated'
           ,@Description = 'Description'

           --select * from insikt.FCObject_Tider where FCProjectID = 387 and Property_DatumID =  20260331


       
        --Declare @objectreferenceid int = 7204

        --
        -- Skicka över Tider till ÄTA-rader
        --

        drop table if exists #Tider
        select
            [FCProjectID] = [t].[FCProjectID]
            ,[FCVersionID] = v.FCVersionID
            ,[CreatedByUserID] = -1
            ,[CreatedDate] = getdate()
            ,[IsDeleted] = [ät].[IsDeleted]
            ,[Property_ÄTA] = [ät].[Property_ÄTAID]
            ,[Property_Namn] = CONCAT(a.DisplayName, ': ', dimtime.[DateName])
            ,[Property_Beskrivning] = isnull([är].[Property_Beskrivning], [t].[Property_Notering])
            ,[Property_Konto] = isnull([är].[Property_Konto], [t].[Property_KontoID])
            ,[Property_Enhet] = isnull([är].[Property_Enhet], 7) --Tim
            ,[Property_Antal] = isnull([är].[Property_Antal], [t].[Property_Antal])
            ,[Property_Enhetspris] = isnull([är].[Property_Enhetspris], [t].[Property_Apris])
            ,[Property_Arvode] = isnull([är].[Property_Arvode], 0)
            ,[Property_Nettosumma] = isnull([är].[Property_Nettosumma], [t].[Property_Belopp])
            ,[Property_Debiterbart_belopp] = isnull([är].[Property_Debiterbart_belopp], [t].[Property_Belopp])
            ,[Property_LinkedObjectReferenceID] = [t].[ID]
            ,[Property_LinkedObjectTypeReferenceID] = 32
            ,[Property_Kategori] = isnull([är].[Property_Kategori], 1) --Arbete/Personal 
            ,[Property_StilÄTA] = 2
        into #Tider
        from insikt.FCObject_Tider t
            inner join insikt.FCObject_ÄTA_Tider ät on 
                t.ID = ät.Property_TiderID
            inner join insikt.FCProject_Versions_IsWriteEnabled v on
                t.FCProjectID = v.FCProjectID 
                and v.ProcessIsWriteEabled = 1
            inner join dw.base_Anställd a on
                a.AnställdID = t.Property_AnställdID
            inner join dw.dim_Time dimtime on
                dimtime.DateID = t.Property_DatumID
            inner join insikt.FCObject_ÄTA äta on
                ät.Property_ÄTAID = äta.ID
            left join insikt.FCObject_ÄTA_Rader är on
                är.Property_LinkedObjectReferenceID = t.ID
                and är.Property_LinkedObjectTypeReferenceID = 32 -- Tider
        where äta.Property_Ekonomistatus not in ('6','7')
                and 
                (
                    t.ID = @ObjectReferenceID -- Uppdatera endast rader kopplade till den specifika tiden
                    or @ObjectReferenceID is null -- Fullständig uppdatering där alla rader uppdateras
                )      



        exec [app].[SyncTable]
            @SourceTable = '#Tider' -- Källtabell
            ,@TargetTable = 'insikt.FCObject_ÄTA_rader' -- Måltabell
            ,@JoinColumns = 'FCProjectID, FCVersionID, Property_ÄTA, Property_LinkedObjectTypeReferenceID, Property_LinkedObjectReferenceID' -- Kolumner i joinvillkor mellan käll- och måltabell.
            --,@ValueColumns = 'ValueColumns' -- Värdekolumner vars data ska uppdateras
            ,@DeleteMode = 3 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted, 3 = Borttagna lämnas kvar (endast insert/update)
            ,@DeleteColumn = '_DoNotUseNormalIsDeletedBehaviourToForceSyncWithSourceIsDeletedColumn_' -- Kolumnnamn på flagga för markering av borttag (Default = IsDeleted)
            ,@TargetFilter = 'exists(
                                select 
                                    1
                                from 
                                    #Tider sync_src 
                                where 
                                    sync_src.FCProjectID = insikt.FCObject_ÄTA_rader.FCProjectID 
                                    and sync_src.FCVersionID = insikt.FCObject_ÄTA_rader.FCVersionID
                                    and sync_src.Property_ÄTA = insikt.FCObject_ÄTA_rader.Property_ÄTA
                                    and sync_src.Property_LinkedObjectReferenceID = insikt.FCObject_ÄTA_rader.Property_LinkedObjectReferenceID
                                    and sync_src.Property_LinkedObjectTypeReferenceID = insikt.FCObject_ÄTA_rader.Property_LinkedObjectTypeReferenceID
                            )' -- Villkor för vilka rader i måltabellen som ska synkroniseras
            ,@SupressWarnings = 1 -- Ge ej varningar.

            

        --
        --Summera huvudet
        --

        if @ObjectReferenceID is null
        begin
            exec [dbo].[ETL_FCObject_ÄTA]  @Type = @Type, @ParamList = @ParamList ,@ParentEventID = @ParentEventID
        end
        else 
        begin

        declare @ÄTAID int = (select Property_ÄTA from #Tider) 
            exec [dbo].[ETL_FCObject_ÄTA]  @Type = @Type, @ParamList = @ParamList ,@ParentEventID = @ParentEventID,  @ObjectReferenceID = @ÄTAID
        end

   exec app.LogEventStop @EventIDStack = @EventIDStack out
   --------------------------------------------------------------------------
end try
begin catch
   --
   -- Rulla tillbaka eventualla transaktioner startade i den här procedurn och logga fel.
   --
   if @TranCount = 0 and @@trancount > 0 rollback tran
   exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
   exec app.ReThrowError
end catch

GO
