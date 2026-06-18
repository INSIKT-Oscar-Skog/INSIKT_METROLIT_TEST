SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_ÄTA_Kostnader]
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
           ,@EventTitle = 'ETL_FCObject_ÄTA_Kostnader'
           ,@Description = 'Description'

   --
   -- Ta fram alla ÄTA:or som är kopplade till alla Kostnader och sätt ihop dem i en kommaseparerad lista
   --
   drop table if exists #ÄTA_Listor
   select
       [KostnaderID] = äk.Property_KostnaderID
       ,[ÄTALista] = string_agg(ä.Property_Nr, ',') within group (order by ä.Property_Nr)
   into #ÄTA_Listor
   -- select *
   from 
       insikt.FCObject_Äta ä 
       inner join insikt.FCObject_ÄTA_Kostnader äk on 
           ä.ID = äk.Property_ÄTAID
   where
       isnull(äk.IsDeleted, 0) = 0
       and 
       (
           äk.Property_KostnaderID = @ObjectReferenceID -- Hämta endast ÄTA:or kopplade till den specifika kostnaden
           or @ObjectReferenceID is null -- Hämta ÄTA:or för alla kostnader
       )
   group by 
       äk.Property_KostnaderID
   
   -- select * from #ÄTA_Listor


   -- Skicka upp denna lista till Kostnader(förälderobjektet)
   update k
   set [Property_ÄTA_Lista] = isnull(äl.ÄTALista, '')
   from 
       insikt.FCObject_Kostnader k
       left join #ÄTA_Listor äl on
           k.ID = äl.KostnaderID
   where
       (
           ID = @ObjectReferenceID -- Uppdatera endast den specifika kostnaden
           or @ObjectReferenceID is null -- Fullständig uppdatering där alla rader uppdateras
       )


   update äk
   set 
       Property_ÄTAtypID = ä.Property_ÄTAtypID
       ,Property_Namn = ä.Property_Namn
   -- select *
   from 
       insikt.FCObject_ÄTA_Kostnader äk
       inner join insikt.FCObject_Äta ä on
           äk.Property_ÄTAID = ä.ID
   where
       (
           äk.Property_KostnaderID = @ObjectReferenceID -- Uppdatera endast rader kopplade till den specifika kostnaden
           or @ObjectReferenceID is null -- Fullständig uppdatering där alla rader uppdateras
       )

   -- Skicka även över denna lista till Fakturaunderlag_Underlag_Kostnadsrader(beror på Kostnader)
   update fuuk
   set Property_ÄTA = isnull(äl.ÄTALista, '')
   from insikt.FCObject_Fakturaunderlag_Underlag_Kostnadsrader fuuk
       inner join insikt.FCObject_Kostnader k on
           fuuk.Property_Referensnyckel = k.Property_Referensnyckel
       inner join insikt.FCObject_Fakturaunderlag_Underlag_Kostnader fuk on
           fuk.ID = fuuk.Property_Underlag_kostnader
       left join #ÄTA_Listor äl on
           k.ID = äl.KostnaderID
   where
       isnull(fuk.Property_Klar, 0) = 0 -- Endast uppdatera rader där underlaget inte är klart, för att undvika att ändra på rader som är klara för fakturering
       and 
       (
           k.ID = @ObjectReferenceID -- Uppdatera endast rader kopplade till den specifika kostnaden
           or @ObjectReferenceID is null -- Fullständig uppdatering där alla rader uppdateras
       )
   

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
