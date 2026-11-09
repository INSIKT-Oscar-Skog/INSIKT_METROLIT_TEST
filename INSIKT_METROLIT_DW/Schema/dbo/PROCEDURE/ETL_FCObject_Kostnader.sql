SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_Kostnader]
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
           ,@EventTitle = 'ETL_FCObject_Kostnader'
           ,@Description = 'Description'

        -- Fullständiga uppdateringar av kostnadsrader, både i kostnader, ÄTA-rader och fakturaunderlag. 
        -- Om @ObjectReferenceID är null så uppdateras alla rader, annars endast de rader som är kopplade till den specifika kostnaden.
        -- Update av belopp i Kostnader
   update k
   set [Property_Belopp] = [Property_Summa] * ([Property_Arvode] + 1)
       -- Logik för att kolla om resurstypen inte ingår i kontogruppen
       ,[Property_Resurstyp_StyleID] = 
                                           case
                                               when r.ResurstypID = 2 and konto.[Code] != '4000' then 1 -- Egentid YA
                                               when r.ResurstypID = 3 and konto.[Code] != '4010' then 1 -- Egentid YA Byggservice
                                               when r.ResurstypID = 4 and konto.[Code] != '4011' then 1 -- Egentid YA Lärling
                                               when r.ResurstypID = 5 and konto.[Code] != '4012' then 1 -- Egentid YA Inhyrd
                                               when r.ResurstypID = 6 and konto.[Code] != '4013' then 1 -- Egentid YA TJM
                                               when r.ResurstypID = 7 and (konto.[Code] not between '4020' and '4028' and konto.[Code] not in ('4030', '4040', '4090')) then 1 -- Egentid
                                               when r.ResurstypID = 8 and (konto.[Code] not between '4100' and '4299') then 1 -- Materialkostnader
                                               when r.ResurstypID = 9 and (konto.[Code] not between '4300' and '4399') then 1 -- UE
                                               when r.ResurstypID = 10 and (konto.[Code] not between '4400' and '4499') then 1 -- UE INST
                                               when r.ResurstypID = 11 and (konto.[Code] not between '4500' and '4699') then 1 -- APO
                                               when r.ResurstypID = 12 and (konto.[Code] not between '4700' and '4799') then 1 -- KNSL
                                               when r.ResurstypID = 13 and (konto.[Code] not between '4800' and '4899') then 1 -- AO
                                               else 0
                                           end
   -- select *
   from 
       insikt.FCObject_Kostnader k
       inner join [INSIKT_METROLIT_DW].dw.base_Konto konto on 
           k.Property_KontoID = konto.KontoID
       inner join [INSIKT_METROLIT_DW].dw.base_Resurstyp r on
           k.Property_ResurstypID = r.ResurstypID
   where
       (
           k.ID = @ObjectReferenceID -- Endast uppdatera kostnaden som ändrats om @ObjectReferenceID inte är null
           or @ObjectReferenceID is null -- Full uppdatering av alla rader om @ObjectReferenceID är null
       )
   

   -- Update av belopp och beskrivning i ÄTA-rader kopplat till kostnaden
   update är
   set 
       är.[Property_Arvode] = k.Property_Arvode    
       ,är.[Property_Nettosumma] = k.Property_Summa
       ,är.[Property_Debiterbart_belopp] = k.Property_Summa * (k.Property_Arvode + 1)
       ,är.[Property_Beskrivning] = k.Property_Notering
       ,är.[Property_Kategori] =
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
   from 
       insikt.FCObject_ÄTA_rader är
       inner join insikt.FCObject_Kostnader k on
           är.Property_LinkedObjectReferenceID = k.ID
           and är.Property_LinkedObjectTypeReferenceID = 31 -- Endast ÄTA-rader kopplade till kostnader
       inner join insikt.FCObject_ÄTA ä on
           är.Property_ÄTA = ä.ID
   where 
       -- Får ej ändra ÄTA-rader kopplade till ÄTA som är godkända att fakturera, fakturerade eller delfakturerade
       ä.Property_Ekonomistatus not in ('6', '7', '8') -- Godkänd att fakturera, Fakturerad, Delfakturerad
       and 
       (
           k.ID = @ObjectReferenceID -- Endast uppdatera ÄTA-rader kopplade till kostnaden som ändrats om @ObjectReferenceID inte är null
           or @ObjectReferenceID is null -- Full uppdatering av alla rader om @ObjectReferenceID är null
       )

   -- Update av belopp i Kostnader(Underlag) kopplat till kostnaden
   update kur
   set 
       kur.[Property_Belopp] = k.Property_Summa
       ,kur.[Property_Arvode] = k.Property_Arvode
       ,kur.[Property_Belopp_att_fakturera_inkl_arvode] = k.Property_Summa * (k.Property_Arvode + 1)
       ,kur.[Property_Beskrivning] = k.Property_Beskrivning
       ,kur.[Property_ÄTA] = k.[Property_ÄTA_Lista]
   -- select *
   from 
       insikt.FCObject_Fakturaunderlag_Underlag_Kostnadsrader kur
       inner join insikt.FCObject_Kostnader k on
           kur.Property_Referensnyckel = k.Property_Referensnyckel
       inner join insikt.FCObject_Fakturaunderlag_Underlag_Kostnader ku on
           kur.Property_Underlag_kostnader = ku.ID
   where
       isnull(ku.Property_Klar, 0) = 0 -- Endast uppdatera underlag som inte är klara för fakturering
       and 
       (
           k.ID = @ObjectReferenceID -- Endast uppdatera underlag kopplade till kostnaden som ändrats om @ObjectReferenceID inte är null
           or @ObjectReferenceID is null -- Full uppdatering av alla rader om @ObjectReferenceID är null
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
