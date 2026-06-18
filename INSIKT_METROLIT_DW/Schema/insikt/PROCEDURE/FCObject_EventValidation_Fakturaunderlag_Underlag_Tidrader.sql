SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Underlag (Tidrader)'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 22'
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlag_Underlag_Tidrader]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 22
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
            ,@EventTitle = 'FCObject_EventValidation_Underlag (Tidrader)'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''


	
    declare @Underlag int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 184) --Underlag tid
    declare @FöregåendeUnderlag int = (select [OldValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 184) --Underlag tid




    if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'


        -- if @EventName = 'FCObject_Deleting'
        -- begin
        --     set @EventStatus = -1
        --     set @EventMessage = 'Borttagning av underlagsrader är inte tillåten.'
        -- end

        if @EventName = 'FCObject_Updating' or @EventName =  'FCObject_Inserting'
        begin
        
        IF EXISTS (
        SELECT 1
        FROM #objectPropertyValues
        WHERE FCObjectPropertyID IN  (191) --193 Inkludera               --189 Ej fakturerbar tid
        AND HasChanged = 1
        )
        BEGIN
            Update f
            set Property_HasChanged = 1
            from insikt.FCObject_Fakturaunderlag_Underlag_Tidrader f
            where f.ID = @ID
            
       
       END
       end

        -- 
        -- Kontrollera om underlaget du försöker byta till är öppet
        -- Denna kontroll kan tas bort när vi för kolumen AllowParentSelection som kan sättas på föräldern. 
        -- 
        if exists (
            select 1
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] fk
            where 
                [ID] = @Underlag
                and fk.[Property_FakturaunderlagstatusID] <> 1 --Öppen
        )
        begin

            select
                @EventStatus = -1
                ,@EventMessage = 'Underlaget du försöker byta till är inte öppet och kan därför inte få nya tidrader kopplade till sig. Vänligen välj ett öppet underlag.'
        
        end

    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'




        --
        -- Uppdatera beräkningarna för tidraden
        --
        exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tidrader]
            @ParentEventID = @ParentEventID
            ,@ObjectReferenceID = @ID

        --
        -- Om tidraden har förändrats uppdatera beräkningar för underlaget
        --
        exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tid]
            @ParentEventID = @ParentEventID
            ,@ObjectReferenceID = @Underlag

        if @Underlag <> @FöregåendeUnderlag
        begin

            -- Om tidraden har bytt underlag, uppdatera beräkningarna för det tidigare underlaget
            exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tid]
                @ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @FöregåendeUnderlag

        end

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
