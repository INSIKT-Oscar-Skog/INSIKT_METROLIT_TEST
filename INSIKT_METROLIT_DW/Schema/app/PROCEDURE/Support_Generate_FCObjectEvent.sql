SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [app].[Support_Generate_FCObjectEvent]
(
    @INSIKT_SYS nvarchar(max) -- SYS-databas där FCObject finns
    ,@FCObjectTypeID int -- FCObjectTypeID
    ,@EventFilter nvarchar(max)  = null -- Like-villkor som filtrerar vilka event som ska genereras, NULL = samtliga FCObjectEvent event.
)
as
set nocount on;
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
 
begin try

if len(@EventFilter) = 0 or @EventFilter is null
    set @EventFilter = N'%'

if ltrim(rtrim(@INSIKT_SYS)) like '[[]%]' set @INSIKT_SYS = parsename(ltrim(rtrim(@INSIKT_SYS)), 1);

 
declare
    @INSIKT_DW nvarchar(max)
    ,@FCObjectTypeName nvarchar(max)
    ,@FCObjectTypeSchemaName nvarchar(max)
    ,@FCObjectTypeDWTableName nvarchar(max)
    ,@FCObjectTypeScopeToFCVersion bit
    ,@FCObjectTypeSQL nvarchar(max) =
        N'select
            @INSIKT_DW = [DWDatabase]
            ,@FCObjectTypeName = [Name]
            ,@FCObjectTypeSchemaName = [DWSchema]
            ,@FCObjectTypeScopeToFCVersion = [ScopeToFCVersion]
            ,@FCObjectTypeDWTableName = [DWTable]
        from ' + quotename(@INSIKT_SYS) + '.[dbo].[FCObjectType]
        where
            [ID] = ' + CAST(@FCObjectTypeID as nvarchar(12))
 
declare @FCObjectTypeParams nvarchar(MAX) = '@INSIKT_DW nvarchar(max) output, @FCObjectTypeName nvarchar(max) output, @FCObjectTypeDwTableName nvarchar(max) output, @FCObjectTypeSchemaName nvarchar(max) output, @FCObjectTypeScopeToFCVersion bit output'
exec sys.sp_executesql
    @stmt = @FCObjectTypeSQL
    ,@params = @FCObjectTypeParams
    ,@INSIKT_DW =  @INSIKT_DW output
    ,@FCObjectTypeName = @FCObjectTypeName output
    ,@FCObjectTypeDWTableName = @FCObjectTypeDWTableName output
    ,@FCObjectTypeSchemaName = @FCObjectTypeSchemaName output
    ,@FCObjectTypeScopeToFCVersion = @FCObjectTypeScopeToFCVersion output
 
if @FCObjectTypeName is null
begin
    raiserror('Den FCObjectType du försöker köra för hittades inte. FCObjectTypeID: %d, FCObjectTypeName: %s', 16, 10, @FCObjectTypeID, @FCObjectTypeName)
end

if @INSIKT_DW is null
    begin
        select distinct @INSIKT_DW = DWDatabase from INSIKT_GDPR_SYS.dbo.DataSources d --where d.DWServer = @@SERVERNAME
        if @@ROWCOUNT != 1 set @INSIKT_DW = DB_NAME()
    end
 
declare
    @FCObjectTypeIdentifier nvarchar(max) = 
        case
            when @FCObjectTypeDWTableName is null then @FCObjectTypeName
            else replace(@FCObjectTypeDWTableName, 'FCObject_', '')
        end;


 
declare 
    @EventHandlerProcName nvarchar(max) = 'FCObject_EventValidation_' + @FCObjectTypeIdentifier
    ,@EventValidationUpdate nvarchar(max)
    ,@EventHandlerProc nvarchar(max)
    ,@EventHandlerProcLogDescription nvarchar(max)
    ,@NewLine nchar(2) = nchar(13) + nchar(10);
 
 
declare @UnionSeparator nvarchar(20) = @NewLine + N'union all' + @NewLine;
--
-- Generate sql for updating eventvalidation
--
;with FCEvents as
(
    select
        EventName = cast(e.EventName as nvarchar(max))
    from
    (
        values
            (N'FCObject_Deleted')
            ,(N'FCObject_Deleting')
            ,(N'FCObject_Inserted')
            ,(N'FCObject_Inserting')
            ,(N'FCObject_UnDeleted')
            ,(N'FCObject_UnDeleting')
            ,(N'FCObject_Updated')
            ,(N'FCObject_Updating')
    ) e(EventName)
)
select @EventValidationUpdate =
    N'delete from ' + QUOTENAME(@INSIKT_SYS) + N'.[dbo].[EventValidation] where [FCObjectTypeID] = ' + cast(@FCObjectTypeID as nvarchar(12)) + @NewLine +
    N'insert into ' + QUOTENAME(@INSIKT_SYS) + N'.[dbo].[EventValidation]([EventName], [SQLQuery], [FCObjectTypeID])' + @NewLine +
    stuff((
        select
            @UnionSeparator +
            N'select ' + @NewLine +
            N'       [EventName] = ''' + e.EventName + N'''' + @NewLine +
            N'      ,[SQLQuery] = ''exec ' + QUOTENAME(@INSIKT_DW) + N'.[insikt].' + quotename(@EventHandlerProcName) + N' ' + @NewLine +
            N'            @EventName = ''''' + e.EventName + '''''' + @NewLine +
            iif(@FCObjectTypeDWTableName is null, N'', '             ,@ID = @ID' + @NewLine) +
            N'             ,@FCObjectID = @FCObjectID' + @NewLine +
            N'             ,@FCVersionID = @FCVersionID' + @NewLine +
            N'             ,@ElementKey = @ElementKey' + @NewLine +
            N'             ,@UserID = @UserID''' + @NewLine +
            N'      ,[FCObjectTypeID] = ' + cast(@FCObjectTypeID as nvarchar(12))
        from FCEvents e
        where e.EventName like @EventFilter
        for xml path(''), type
    ).value('.', 'nvarchar(max)'), 1, len(@UnionSeparator), '') -- remove first separator
 
--
-- Generate log description for the fcobject procedure
--
select @EventHandlerProcLogDescription = N'''@EventName = '' + @EventName' + iif(@FCObjectTypeDWTableName is null, N'', N'
                            + iif(@ID is null, N'''', N'', @ID = '' + CAST(@ID as nvarchar(MAX)))') + N'
                            + iif(@FCObjectID is null, N'''', N'', @FCObjectID = '' + CAST(@FCObjectID as nvarchar(MAX)))
                            + iif(@FCVersionID is null, N'''', N'', @FCVersionID = '' + CAST(@FCVersionID as nvarchar(MAX)))
                            + iif(@ElementKey is null, N'''', N'', @ElementKey = '' + @ElementKey)
                            + iif(@UserID is null, N'''', N'', @UserID = '' + CAST(@UserID as nvarchar(MAX)))
                            + iif(@FCObjectTypeID is null, N'''', N'', @FCObjectTypeID = '' + CAST(@FCObjectTypeID as nvarchar(MAX)))'
 
--
-- Generate object definition for the fcobject procedure
--
 
select @EventHandlerProc =
N'
--
-- Eventhantering för FCObject: '' + ' + @EventHandlerProcName + N'''
--
 
-- Stubbkod för denna procedur är genererad via:
/*
exec ' + @ProcName  + '' + ' @INSIKT_SYS = ''' + @INSIKT_SYS + N''', ' + '@FCObjectTypeID = ' + cast(@FCObjectTypeID as nvarchar(max)) + N'
*/
create procedure [insikt].' + quotename(@EventHandlerProcName) + '
(
    @EventName nvarchar(50)' + iif(@FCObjectTypeDWTableName is null, N'', N'
    ,@ID int') + N'
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = ' + CAST(@FCObjectTypeID as nvarchar(12)) + '
    ,@ParentEventID int = null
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
 
    declare @LogDescription nvarchar(max) = ' + @EventHandlerProcLogDescription + ';
    declare @LogData nvarchar(max) = (select * from #objectPropertyValues for json auto);
 
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = ''' + @EventHandlerProcName + '''
            ,@Description = @LogDescription
            ,@EventData = @LogData;
 
    declare 
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = ''''
 
    /*
        Temptabell som INSIKT skapar upp och fyller med alla värden för fcobjectegenskaperna
        create table #objectPropertyValues
        (
            [FCObjectPropertyID] int       
            ,[ValueNumeric] float
            ,[ValueString] nvarchar(MAX)
            ,[FCObjectPropertyPredefinedValueID] int
            ,[OldValueNumeric] float
            ,[OldValueString] nvarchar(MAX)
            ,[OldFCObjectPropertyPredefinedValueID] int
            ,[HasChanged] bit
        )
    */
 
    if @EventName like ''%ing''
    begin
        --
        -- Changing
        --
        print ''FCObject is about to be changed (or created)''
 
    end
    else if @EventName like ''%ed''
    begin
        --
        -- Changed
        --
        print ''FCObject is changed (or created)''
        
    end
 
    select
        [Status] = @EventStatus
        ,[Message] = @EventMessage
 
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
'
print '--'
print '-- Lägg till event i EventValidation'
print '--'
exec app.PrintMax @EventValidationUpdate
print 'GO'
print ''
print ''
print '--'
print '-- Stubbe med rätt parametrar, loggning och felhantering som är bra att utgå ifrån.'
print '--'
print ''
print 'GO'
exec app.PrintMax @EventHandlerProc
print 'GO'
 
end try
begin catch
    throw;
end catch

GO
