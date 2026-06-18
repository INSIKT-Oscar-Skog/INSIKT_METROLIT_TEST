SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Inköp'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 16'
*/
create procedure [insikt].[FCObject_EventValidation_Inköp]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 16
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

    declare @LogDescription nvarchar(max) = '@EventName = ' + @EventName
                            + iif(@ID is null, N'', N', @ID = ' + CAST(@ID as nvarchar(MAX)))
                            + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + CAST(@FCObjectID as nvarchar(MAX)))
                            + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + CAST(@FCVersionID as nvarchar(MAX)))
                            + iif(@ElementKey is null, N'', N', @ElementKey = ' + @ElementKey)
                            + iif(@UserID is null, N'', N', @UserID = ' + CAST(@UserID as nvarchar(MAX)))
                            + iif(@FCObjectTypeID is null, N'', N', @FCObjectTypeID = ' + CAST(@FCObjectTypeID as nvarchar(MAX)))

    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'FCObject_EventValidation_Inköp'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''


    if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'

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
                    ,@EventMessage = ''Kombinationen finns redan (den kan vara avaktiverad).''

            end


        */
    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'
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


GO
