SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_ParentFCProject_Kontraktsumma]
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
           ,@EventTitle = 'ETL_ParentFCProject_Kontraktsumma'
           ,@Description = 'Description'

    -- Test declare @FCProjectID int = 333

    drop table if exists #combo
    create table #combo
    (
        FCProjectID int
    )

    insert into #combo
    select 
        [FCProjectID]
    -- select *
    from
        [dbo].[TriggerEvent_FCProject_Kontaktssumma]
    union
    select 
        [FCProjectID]
    from
        dw.base_FCProject
    where
        FCProjectID = @FCProjectID

    -- select * from #combo

    drop table if exists #FCProjectPropertyValue
    ;with huvudprojekt as
    (
        select distinct
            FCProjectID = fcp.[HuvudFCProjectID]
        from 
            #combo c
            inner join [dw].[base_FCProject] fcp on
                fcp.FCProjectID = c.FCProjectID
    )
    select
        [ProjectID] = fcp.[HuvudFCProjectID]
        ,[ProjectPropertyID] = 45 -- Kontraktsumma
        ,[ValueNumeric] = sum(fcp.[Kontraktsumma])
        ,[ModifiedBy] = -1
        ,[ModifiedDate] = getdate()
    into #FCProjectPropertyValue
    from
        huvudprojekt hp
        inner join [dw].[base_FCProject] fcp on
            fcp.HuvudFCProjectID = hp.FCProjectID
    group by
        fcp.[HuvudFCProjectID]

    -- select * from #FCProjectPropertyValue

    --
    -- Sätt kontraktsumma på huvudprojekt i FCProjectPropertyValue
    --
    exec [app].[SyncTable]
        @SourceTable = '#FCProjectPropertyValue' -- Källtabell
        ,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]' -- Måltabell
        ,@JoinColumns = 'ProjectID, ProjectPropertyID' -- Kolumner i joinvillkor mellan käll- och måltabell.
        ,@DeleteMode = 3 -- Hur ska borttag hanteras. 1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted, 3 = Borttagna lämnas kvar (endast insert/update)
        ,@SupressWarnings = 1 -- Ge ej varningar.
        ,@Debug = 0 -- Debugläge på eller av. Vid @Debug = 1 så skrivs synkroniserings-sqlen ut istället för att exekveras.

    -- Sätt @FCProjectID till det projekt som uppdaterats så att vi kan skicka det i eventet nedan
    select
        @FCProjectID = FCProjectID
    from 
        #combo

    exec [dbo].[ETL_DimensionPart_FCProject]
		@Type = 'FCProject_Updated'
		,@FCProjectID = @FCProjectID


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
