SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_ROT]
(
   @Type nvarchar(4000) = null
   ,@ParamList nvarchar(4000) = null
   ,@ParentEventID int = null
   ,@FCProjectID int = null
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
           ,@EventTitle = 'ETL_FCObject_Fakturaunderlag_Underlag_ROT'
           ,@Description = 'Description'

   --------------------------------------------------------------------------
   -- Huvudkod
   --------------------------------------------------------------------------
   declare @Incremental bit = iif(@Type = 'Incremental', 1, 0)

   -- Testa koden
   -- declare
   --    @IncUpdate int = 1
   --    ,@FCProjectID int = 8

	drop table if exists #run_type_filter
   create table #run_type_filter

   (
      FCProjectID int not null
      primary key clustered (FCProjectID)
   )

   if @Incremental = 1
      begin
         insert into #run_type_filter
         select distinct
            [FCProjectID] = @FCProjectID
      end
   else
       begin
         insert into #run_type_filter
         select distinct
			   [FCProjectID]
         from [insikt].[FCProject_Versions] 
         where [ProcessIsWriteEnabled] = 1
       end

   -- select * from #run_type_filter
   
   declare
      @ROT_Avdrag float = 0.3 -- Standard ROT-avdrag

    drop table if exists #FCObject_Fakturaunderlag_Underlag_ROT
    select
         ROT.ID
         ,Property_Matrialkostnad_Totalt = 
                  -- Alla materialkostnader
                  (
                     isnull(Property_Matrialkostnad_Bygg_Platssättning, 0)
                     + isnull(Property_Matrialkostnad_El, 0)
                     + isnull(Property_Matrialkostnad_Glas_Plåt, 0)
                     + isnull(Property_Matrialkostnad_Mark_Dränering, 0)
                     + isnull(Property_Matrialkostnad_Murning, 0)
                     + isnull(Property_Matrialkostnad_Målning_Tapetsering, 0)
                     + isnull(Property_Matrialkostnad_VVS, 0)
                  )
         ,Property_Arbetade_Timmar_Totalt = 
                  -- Alla arbetade timmar
                  (
                     isnull(Property_Timmar_Bygg_Platssättning, 0)
                     + isnull(Property_Timmar_El, 0)
                     + isnull(Property_Timmar_Glas_Plåt, 0)
                     + isnull(Property_Timmar_Mark_Dränering, 0)
                     + isnull(Property_Timmar_Murning, 0)
                     + isnull(Property_Timmar_Målning_Tapetsering, 0)
                     + isnull(Property_Timmar_VVS, 0)
                  )
         ,Property_Betalt_belopp =
                  -- Arbetskostnad efter ROT-avdrag
                  isnull(Property_Arbetskostnad_Totalt_Arbetade_Timmar, 0)
                  *
                  (1 - @ROT_Avdrag)
         ,Property_Begärt_belopp =
                  -- Arbetskostnad - Betalt belopp
                  isnull(Property_Arbetskostnad_Totalt_Arbetade_Timmar, 0)
                  -
                  (
                     isnull(Property_Arbetskostnad_Totalt_Arbetade_Timmar, 0)
                     *
                     (1 - @ROT_Avdrag)
                  )
         ,Property_Kontroll =
                  -- Kontrollberäkning för att se om det är en differens mellan fakturabelopp och summan av kostnaderna
                  (
                     isnull(Property_Fakturans_bruttobelopp, 0)
                     -
                     (
                        (
                           isnull(Property_Matrialkostnad_Bygg_Platssättning, 0)
                           + isnull(Property_Matrialkostnad_El, 0)
                           + isnull(Property_Matrialkostnad_Glas_Plåt, 0)
                           + isnull(Property_Matrialkostnad_Mark_Dränering, 0)
                           + isnull(Property_Matrialkostnad_Murning, 0)
                           + isnull(Property_Matrialkostnad_Målning_Tapetsering, 0)
                           + isnull(Property_Matrialkostnad_VVS, 0)
                           + isnull(Property_Övrig_Kostnad, 0)
                        )
                        + isnull(Property_Arbetskostnad_Totalt_Arbetade_Timmar, 0)
                     )
                  )
                                 
   into #FCObject_Fakturaunderlag_Underlag_ROT
   --select *
   from insikt.FCObject_Fakturaunderlag_Underlag_ROT ROT
      inner join #run_type_filter rtf -- Filter för körningstyp
         on ROT.FCProjectID = rtf.FCProjectID
   where
      isnull(IsDeleted, 0) = 0

   -- select * from #FCObject_Fakturaunderlag_Underlag_ROT
   -- select * from insikt.FCObject_Fakturaunderlag_Underlag_ROT

   exec [app].[SyncTable]
      @SourceTable = '#FCObject_Fakturaunderlag_Underlag_ROT' -- Källtabell
      ,@TargetTable = 'insikt.FCObject_Fakturaunderlag_Underlag_ROT' -- Måltabell
      ,@DeleteMode = 1 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted,  3 = Borttagna lämnas kvar (endast insert/update)
      ,@Debug  = 0 -- Debugläge på eller av. Vid @Debug = 1 så skrivs synkroniserings-sqlen ut iställe för att exekveras.


   --------------------------------------------------------------------------
   -- Rensa upp temporära tabeller
   drop table if exists #FCObject_Fakturaunderlag_Underlag_ROT
   drop table if exists #run_type_filter
   ----------------------------------------------------------------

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
