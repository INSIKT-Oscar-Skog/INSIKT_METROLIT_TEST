SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [dbo].[ETL_FCObject_ÄTA_Tider]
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
           ,@EventTitle = 'ETL_FCObject_ÄTA_Tider'
           ,@Description = 'Description'

    declare
        @ÄTALista nvarchar(max) -- Variable för att hålla ihop alla ÄTA:or i en kommaseparerad lista

 
        --
        -- Ta fram alla ÄTA:or som är kopplade till alla Tider och sätt ihop dem i en kommaseparerad lista
        --
        drop table if exists #ÄTA_Listor
        select
            [TiderID] = ät.Property_TiderID
            ,[ÄTALista] = string_agg(ä.Property_Nr, ',') within group (order by ä.Property_Nr)
        into #ÄTA_Listor
        -- select *
        from 
            insikt.FCObject_Äta ä 
            inner join insikt.FCObject_ÄTA_Tider ät on 
                ä.ID = ät.Property_ÄTAID
        where
            isnull(ät.IsDeleted, 0) = 0
           and
           (
               ät.Property_TiderID = @ObjectReferenceID
               or @ObjectReferenceID is null
           )
        group by 
            ät.Property_TiderID
            
 




        -- Skicka upp denna lista till Tider(förälderobjektet)
        update t
        set [Property_ÄTA_Lista] = a.[ÄTALista]
        -- select *
        from 
            insikt.FCObject_Tider t
            inner join #ÄTA_Listor a on
                t.ID = a.TiderID
       where
           (
               t.ID = @ObjectReferenceID
               or @ObjectReferenceID is null
           )



        update ät
        set Property_ÄTAtypID = ä.Property_ÄTAtypID
            ,Property_Namn = ä.Property_Namn
        -- select *
        from insikt.FCObject_ÄTA_Tider ät
            inner join insikt.FCObject_Äta ä on
                ät.Property_ÄTAID = ä.ID
           where
       (
           ät.Property_TiderID = @ObjectReferenceID
           or @ObjectReferenceID is null
       )


         --Skicka även över denna lista till Fakturaunderlag_Underlag_tidrader (beror på Tider)
        update fuut
        set Property_ÄTA = a.[ÄTALista]
        from insikt.FCObject_Fakturaunderlag_Underlag_Tidrader fuut
            inner join insikt.FCObject_Tider t on
                fuut.Property_Referensnyckel = t.Property_Referensnyckel
            inner join #ÄTA_Listor a on
                t.ID = a.TiderID
            inner join insikt.FCObject_Fakturaunderlag_Underlag_tid fut on
                fut.ID = fuut.Property_Underlag_tid
        where
            isnull(fut.Property_Klar, 0) = 0 -- Endast uppdatera rader där underlaget inte är klart, för att undvika att ändra på rader som är klara för fakturering
            and
           (
               t.ID = @ObjectReferenceID
               or @ObjectReferenceID is null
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
