SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_ÄTA_Kostnader_ToRelated]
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
           ,@EventTitle = 'ETL_FCObject_ÄTA_Kostnader_ToRelated'
           ,@Description = 'Description'
        -- TEST
        --declare @ObjectReferenceID int = null
        -- declare @ObjectReferenceID int = 70

   --
   -- Skicka över Kostnader till ÄTA-rader för det objekt som identifieras av @ObjectReferenceID annars fullständig.
   --
   drop table if exists #FCObject_ÄTA_rader
   select
       [FCProjectID] = [k].[FCProjectID]
       ,[FCVersionID] = v.FCVersionID
       ,[CreatedByUserID] = -1
       ,[CreatedDate] = getdate()
       ,[IsDeleted] = [äk].[IsDeleted]
       ,[Property_ÄTA] = [äk].[Property_ÄTAID]
       ,[Property_Namn] = concat_ws(' - ', [l].[DisplayName], [k].[Property_Fakturanummer])
       ,[Property_Beskrivning] = [k].[Property_Notering]
       ,[Property_Konto] = [k].[Property_KontoID]
       ,[Property_Enhet] = null
       ,[Property_Antal] = 1
       ,[Property_Enhetspris] = [k].[Property_Summa]
       ,[Property_Arvode] = [k].[Property_Arvode]
       ,[Property_Nettosumma] = [k].[Property_Summa]
       ,[Property_Debiterbart_belopp] = [k].[Property_Belopp]
       ,[Property_LinkedObjectTypeReferenceID] = 31
       ,[Property_LinkedObjectReferenceID] = [k].[ID] 
       ,[Property_Kategori] =  
                               case
                                   -- Egentid YA, Egentid YA Byggservice, Egentid YA Lärling, Egentid YA Inhyrd, Egentid YA TJM, Egentid
                                   when k.Property_ResurstypID in (2, 3, 4, 5, 6, 7) then 1 -- Arbete/personal
                                   -- MTRL
                                   when k.Property_ResurstypID = 8 then 2 -- Materialkostnader
                                   -- APO
                                   when k.Property_ResurstypID = 13 then 3 -- Maskin/hjälpmedel
                                   -- UE, UE-INST, KNSL
                                   when k.Property_ResurstypID in (9, 10, 12) then 4 -- UE
                                   else null 
                               end
       ,[Property_StilÄTA] = 1
       ,[Property_Fakturanummer] = [k].[Property_Fakturanummer]
   into #FCObject_ÄTA_rader
   -- select *
   from insikt.FCObject_Kostnader k
       inner join insikt.FCObject_ÄTA_Kostnader äk on 
           k.ID = äk.Property_KostnaderID
       inner join insikt.FCObject_ÄTA ä on
           äk.Property_ÄTAID = ä.ID
       inner join dw.base_Leverantör l on
           l.LeverantörID = k.Property_LeverantörID
       inner join insikt.FCProject_Versions_IsWriteEnabled v on
           k.FCProjectID = v.FCProjectID 
           and v.ProcessIsWriteEabled = 1
   where 
       -- Får ej ändra ÄTA-rader kopplade till ÄTA som är godkända att fakturera, fakturerade eller delfakturerade
       ä.Property_Ekonomistatus not in ('6', '7', '8') -- Godkänd att fakturera, Fakturerad, Delfakturerad
       and 
       (
           k.ID = @ObjectReferenceID -- Uppdatera endast rader kopplade till den specifika kostnaden
           or @ObjectReferenceID is null -- Fullständig uppdatering där alla rader uppdateras
       )
 
   -- select * from #FCObject_ÄTA_rader
 
 
   exec [app].[SyncTable]
       @SourceTable = '#FCObject_ÄTA_rader' -- Källtabell
       ,@TargetTable = 'insikt.FCObject_ÄTA_rader' -- Måltabell
       ,@JoinColumns = 'FCProjectID, FCVersionID, Property_ÄTA, Property_LinkedObjectTypeReferenceID, Property_LinkedObjectReferenceID' -- Kolumner i joinvillkor mellan käll- och måltabell.
       --,@ValueColumns = 'ValueColumns' -- Värdekolumner vars data ska uppdateras
       ,@DeleteMode = 3 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted, 3 = Borttagna lämnas kvar (endast insert/update)
       ,@DeleteColumn = '_DoNotUseNormalIsDeletedBehaviourToForceSyncWithSourceIsDeletedColumn_' -- Kolumnnamn på flagga för markering av borttag (Default = IsDeleted)
       ,@TargetFilter = 'exists(
                           select 
                               1
                           from 
                               #FCObject_ÄTA_rader sync_src 
                           where 
                               sync_src.FCProjectID = insikt.FCObject_ÄTA_rader.FCProjectID 
                               and sync_src.FCVersionID = insikt.FCObject_ÄTA_rader.FCVersionID
                               and sync_src.Property_ÄTA = insikt.FCObject_ÄTA_rader.Property_ÄTA
                               and sync_src.Property_LinkedObjectTypeReferenceID = insikt.FCObject_ÄTA_rader.Property_LinkedObjectTypeReferenceID
                               and sync_src.Property_LinkedObjectReferenceID = insikt.FCObject_ÄTA_rader.Property_LinkedObjectReferenceID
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

    declare @ÄTAID int = (select top 1 Property_ÄTA from #FCObject_ÄTA_rader) 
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
