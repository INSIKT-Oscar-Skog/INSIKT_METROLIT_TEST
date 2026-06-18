SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_FCObject_Kostnader_Arvode]
(
   @Type nvarchar(4000) = null
   ,@ParamList nvarchar(4000) = null
   ,@ParentEventID int = null
   ,@FCProjectID int = null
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
           ,@EventTitle = 'ETL_Kostnader_Arvode'
           ,@Description = 'Description'



    -- Test declare @FCProjectID int = 290, @ObjectReferenceID int = null
    drop table if exists #combo
    create table #combo
    (
        FCProjectID int
    )

    insert into #combo
    select 
        FCProjectID = FCProjectID
    from
        [dbo].[FCProject_TriggerIncUpdateEvent_Kostnader]
    union
    select 
        FCProjectID = @FCProjectID

    drop table if exists #Kostnader_Arvode
    select
        [ID] = k.ID
        ,[Property_Arvode] =
                            case
                                when k.Property_ResurstypID = 8 then pv.[Arvode Matrial_84]
                                when k.Property_ResurstypID in (9, 10) then pv.[Arvode UE/UE-INST_83]
                                when k.Property_ResurstypID = 12 then pv.[Arvode Konsult_85]
                                when k.Property_ResurstypID = 14 then pv.[Arvode Hjälpmedel enligt ab/abt_86]
                                else 0
                            end
    into #Kostnader_Arvode
    -- select *
    from 
        insikt.FCObject_Kostnader k
        inner join dw.base_FCProject_FCProjectSource_PropertyValues pv on 
            pv.FCProjectID = k.FCProjectID
        inner join #combo c on
            c.FCProjectID = k.FCProjectID
        where
        (
            k.ID = @ObjectReferenceID
            or @ObjectReferenceID is null
        )

    -- select * from #Kostnader_Arvode


    exec [app].[SyncTable]
        @SourceTable = '#Kostnader_Arvode' -- Källtabell
        ,@TargetTable = 'insikt.FCObject_Kostnader' -- Måltabell
        ,@JoinColumns = 'ID' -- Kolumner i joinvillkor mellan käll- och måltabell.
        ,@DeleteMode = 3 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted, 3 = Borttagna lämnas kvar (endast insert/update)
        ,@SupressWarnings = 0 -- Ge ej varningar.
        ,@Debug = 0 -- Debugläge på eller av. Vid @Debug = 1 så skrivs synkroniserings-sqlen ut istället för att exekveras.

   
    exec [dbo].[ETL_FCObject_Kostnader]
        @Type = @Type
        ,@ParamList = @ParamList
        ,@ParentEventID = @ParentEventID
        ,@ObjectReferenceID = @ObjectReferenceID
   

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
