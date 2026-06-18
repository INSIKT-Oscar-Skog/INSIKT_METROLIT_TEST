SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Underlag (Tid)'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 21'
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlag_Underlag_Tid]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 21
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
            ,@EventTitle = 'FCObject_EventValidation_Underlag (Tid)'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''


    if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'

        --Kolla ifall underlaget är kopplat till ett fakturaunderlag

		-- ##fakturaunderlag finns inte än bc\triandori##


        if exists (
            select 1
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft
                inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                    fRad.[Property_Underlag] = ft.[FCObjectID]
                inner join [insikt].[FCObject_Fakturaunderlag] f on 
                    f.[ID] = fRad.[Property_Fakturaunderlag]
            where
                ft.[ID] = @ID
        )
        begin
            select
                @EventStatus = 0
                ,@EventMessage = 'Är du säker på att vill öppna underlaget?'
                                + ' Underlaget är kopplat i fakturaunderlag och kopplingen kommer att raderas.'
                                
        end

    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

        -- Uppdatera fakturaunderlagstatus till "Klar" och lås alla tidrader


	
        if exists (
            select 1
            from #objectPropertyValues
            where
                [FCObjectPropertyID] = 183 -- Klar
                and [HasChanged] = 1
                and [ValueNumeric] = 1
        )
        begin

            update f
            set [Property_FakturaunderlagstatusID] = 2 --Klar
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] f
            where
                f.[ID] = @ID

            update fRad
            set [IsReadOnly] = 1 --Ej skrivbar
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tidrader] fRad
            where
                fRad.[Property_Underlag_tid] = @ID
      
            -- Skapa nya underlag för tid vid klarmarkering och kopiera med tidraderna som blivit exkluderade
            exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tid_Skapa]
                @ParentEventID = @ParentEventID
                ,@FCProjectID = @ElementKey

            exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tidrader_Skapa] 
                @ParentEventID = @ParentEventID
                ,@FCProjectID = @ElementKey

        end

        -- Uppdatera fakturaunderlagstatus till "Öppen" och lås upp alla tidrader
        if exists (
        select 1
        from #objectPropertyValues
        where
            [FCObjectPropertyID] = 183 -- Klar
            and [HasChanged] = 1
            and [ValueNumeric] = 0
        )
        begin

            update f
            set [Property_FakturaunderlagstatusID] = 1 --Öppen
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] f
            where
                f.[ID] = @ID

            update fRad
            set [IsReadOnly] = 0 --Skrivbar
            from [insikt].[FCObject_Fakturaunderlag_Underlag_Tidrader] fRad
            where
                fRad.[Property_Underlag_tid] = @ID

            --Kolla ifall underlaget är kopplat till ett fakturaunderlag
			
			-- ##fakturaunderlag finns inte än bc\triandori##

            if exists (
                select 1
                from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft
                    inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                        fRad.[Property_Underlag] = ft.[FCObjectID]
                    inner join [insikt].[FCObject_Fakturaunderlag] f on 
                        f.[ID] = fRad.[Property_Fakturaunderlag]
                where
                    ft.[ID] = @ID
            )
            begin
                 declare @Fakturaunderlag int = 
                (
                    select top 1 
                        [ID] = f.[ID]
                    from [insikt].[FCObject_Fakturaunderlag] f
                        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                            fRad.[Property_Fakturaunderlag] = f.[ID]
                        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft on
                            ft.[FCObjectID] = fRad.[Property_Underlag]
                    where
                        ft.[ID] = @ID
                )
		
                delete f
                from [insikt].[FCObject_Fakturaunderlagsrader] f
                    inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft on
                        ft.[FCObjectID] = f.[Property_Underlag]
                where
                    ft.[ID] = @ID
		
                exec [dbo].[ETL_FCObject_Fakturaunderlag]
                    @ParentEventID = @ParentEventID
                    ,@ObjectReferenceID = @Fakturaunderlag
                                    
            end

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
