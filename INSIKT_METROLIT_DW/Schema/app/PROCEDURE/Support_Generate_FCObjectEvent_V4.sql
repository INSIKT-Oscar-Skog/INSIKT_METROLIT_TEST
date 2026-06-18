SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE procedure [app].[Support_Generate_FCObjectEvent_V4]
(
    @INSIKT_SYS nvarchar(max) -- SYS-databas där FCObject finns
    ,@FCObjectTypeID int -- FCObjectTypeID
)
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount

begin try

declare @INSIKT_DW nvarchar(max)
        ,@FCObjectTypeName nvarchar(max)
        ,@FCObjectTypeSQL nvarchar(max) =
        N'select
            @INSIKT_DW = [DWDatabase]
            ,@FCObjectTypeName = [Name]
        from ' + @INSIKT_SYS + '.[dbo].[FCObjectType]
        where
            [ID] = ' + CAST(@FCObjectTypeID as nvarchar(12))

declare @FCObjectTypeParams nvarchar(MAX) = '@INSIKT_DW nvarchar(max) output, @FCObjectTypeName nvarchar(max) output '
exec sys.sp_executesql
    @stmt = @FCObjectTypeSQL
    ,@params = @FCObjectTypeParams
    ,@INSIKT_DW =  @INSIKT_DW output
    ,@FCObjectTypeName = @FCObjectTypeName output

if @INSIKT_DW is null
begin
        raiserror('The data location for the FCObjectType has to be in DW (Mode). FCObjectTypeID: %d, FCObjectTypeName: %s', 16, 10, @FCObjectTypeID, @FCObjectTypeName)
end

declare @EventHandlerProcName nvarchar(max) = 'FCObject_EventValidation_' + @FCObjectTypeName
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
    'delete from ' + QUOTENAME(@INSIKT_SYS) + '.[dbo].[EventValidation] where [FCObjectTypeID] = ' + cast(@FCObjectTypeID as nvarchar(12)) + @NewLine +
    'insert into ' + QUOTENAME(@INSIKT_SYS) + '.[dbo].[EventValidation]([EventName], [SQLQuery], [FCObjectTypeID])' + @NewLine +
    stuff((
        select
            @UnionSeparator +
            N'select ' + @NewLine +
            '       [EventName] = ''' + e.EventName + '''' + @NewLine +
            '      ,[SQLQuery] = ''exec ' + QUOTENAME(@INSIKT_DW) + N'.[insikt].[' + @EventHandlerProcName + '] ' + @NewLine +
            '            @EventName = ''''' + e.EventName + '''''' + @NewLine +
            '             ,@ID = @ID' + @NewLine +
            '             ,@FCObjectID = @FCObjectID' + @NewLine +
            '             ,@FCVersionID = @FCVersionID' + @NewLine +
            '             ,@ElementKey = @ElementKey' + @NewLine +
            '             ,@UserID = @UserID''' + @NewLine +
            '      ,[FCObjectTypeID] = ' + cast(@FCObjectTypeID as nvarchar(12))
        from FCEvents e
        for xml path(''), type
    ).value('.', 'nvarchar(max)'), 1, len(@UnionSeparator), '') -- remove first separator

--
-- Generate log description for the fcobject procedure
--
select @EventHandlerProcLogDescription = N'''@EventName = '' + @EventName
                            + iif(@ID is null, N'''', N'', @ID = '' + CAST(@ID as nvarchar(MAX)))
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
exec [app].[Support_Generate_FCObjectEvent] ''' + @INSIKT_SYS + N''', ' + cast(@FCObjectTypeID as nvarchar(max)) + N'''
*/
create procedure [insikt].[' + @EventHandlerProcName + ']
(
    @EventName nvarchar(50)
    ,@ID int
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

    declare @LogDescription nvarchar(max) = ' + @EventHandlerProcLogDescription + '

    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = ''' + @EventHandlerProcName + '''
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''''


    if @EventName like ''%ing''
    begin
        --
        -- Changing
        --
        print ''FCObject is about to be changed (or created)''

        /*
        --
        -- Verifiera så att dubletter inte finns
        --

            declare @Property_KontoID int = (select [ValueNumeric] #objectPropertyValues where [FCProjectPropertyID] = 103)

            if exists
            (
                select
                    1
                from [insikt].[FCObject_Inköp]
                where
                    (
                        [ID] <> @ID
                        or @ID is null
                    )
                    and [FCProjectID] = @ElementKey
                    and [FCVersionID] = @FCVersionID
                    and [Property_KontoID] = @Property_KontoID

            )
            begin

                select
                    @EventStatus = -1
                    ,@EventMessage = ''''Kombinationen finns redan (den kan vara avaktiverad).''''

            end


        */
    end
    else if @EventName like ''%ed''
    begin
        --
        -- Changed
        --
        print ''FCObject is changed (or created)''
        /*

            --
            -- Räkna om Inköpsavvikelse
            --
             exec [dbo].[ETL_FCObject_Inköp]
                    @Type = null
                    ,@ParamList = null
                    ,@ParentEventID = @ParentEventID
                    ,@ObjectReferenceID = @ID

            --
            -- Trigga procedur för laddning av faktatabell vid förändring av egenskapen I prognos
            --
            if exists (
                select 1
                from #objectPropertyValues
                where
                    [FCObjectPropertyID] = 113 -- I prognos
                    and [HasChanged] = 1
            )
            begin

                insert into [dbo].[FCProject_TriggerIncUpdateEvent]
                (
                    [FCProjectID]
                    ,[FCVersionID]
                    ,[ProcessAdd_Inköp]
                )
                select
                    [FCProjectID]
                    ,[FCVersionID]
                    ,[ProcessAdd_Inköp] = 1
                from [insikt].[FCObject_Inköp]
                where
                    [ID] = @ID

            end

        */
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
