SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE procedure [dbo].[ETL_DimensionPart_FCProject]
(
    @Type nvarchar(4000) = null
    ,@ParamList nvarchar(4000) = null  
    ,@ParentEventID int = null
    ,@ChangeUser nvarchar(max) = '[dbo].[ETL_DimensionPart_FCProject]'
    ,@FCProjectID int = null
    ,@FCTypeID int = 2
    ,@Debug bit = 0
     
)
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
 
declare @descriptionText nvarchar(max) = concat('FCProjectID (', coalesce(convert(varchar(max),@FCProjectID),'<All>'),')')
 
 
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ETL Dimension Part: FCProject'
            ,@Description = @descriptionText
 
             
    drop table if exists #FCProject_SourceData
    drop table if exists #FCProjectID
 
    create table #FCProject (ID int primary key not null)
    -- create clustered index tmp_table_IX_FCProject on #FCProject (ID)
 
    if (@FCProjectID is null)
        insert into #FCProject (ID)
        select
            p.ID
        from
            [INSIKT_METROLIT_SYS].dbo.FCProject p
        where
            p.FCTypeID = @FCTypeID
    else
        insert into #FCProject (ID)
        values(@FCProjectID)
 
    select
        *
    into
        #FCProject_SourceData
    --select *
    from
        [dw].[base_FCProject_FCProjectSource] s
        inner join #FCProject p on
            s.FCProjectID = p.ID
   
    declare @TargetFilter nvarchar(max) = N''
            ,@RowsAffected int = 0
    if(@FCProjectID is not null)
    begin
        select @TargetFilter = N'[FCProjectID] = ' + cast(@FCProjectID as nvarchar(max))
    end
 
    exec @RowsAffected = app.SyncTable
        @SourceTable = '#FCProject_SourceData'
        ,@TargetTable = '[dw].[base_FCProject]'
        ,@DeleteMode = 1
        ,@DeleteColumn = '_DoNotUseNormalIsDeletedBehaviourToForceSyncWithSourceIsDeletedColumn_'
        ,@TargetFilter = @TargetFilter
        ,@SynchronizedBy = @ChangeUser
        ,@Debug = @Debug
 
    if(@RowsAffected >0)
    begin
        declare @RowsAffectedDescription nvarchar(max) = concat('Rows updated: ', @RowsAffected)
        exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = '[dbo].[FCProject_TriggerIncUpdateEvent]'
            ,@Description = @RowsAffectedDescription
 
        insert into dbo.FCProject_TriggerIncUpdateEvent (ProcessUpdate_INSIKTProjekt)
        values(1)
 
        exec app.LogEventStop @EventIDStack = @EventIDStack out
    end
 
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
