SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ÄTA Kostnader
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 33
*/
CREATE procedure [insikt].[FCObject_EventValidation_ÄTA Kostnader]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@ÄTAID int = NULL
    ,@ParentEventID int = null
    ,@KostnaderID int = null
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
    declare @LogDescription nvarchar(max)
    select @LogDescription =
        '@EventName = ''' + @EventName + ''''
        + iif(@ID is null, N'', N', @ID = ' + cast(@ID as nvarchar(max)))
        + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + cast(@FCObjectID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@ÄTAID is null, N'', N', @ÄTAID = ' + cast(@ÄTAID as nvarchar(max)))
        + iif(@KostnaderID is null, N'', N', @KostnaderID = ' + cast(@KostnaderID as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ÄTA Kostnader'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'
  
      
    if @EventName like '%ing'
        begin
            --
            -- Changing
            --
            print 'FCObject is about to be changed (or created)'
 
            
            --
            -- Verifiera så att dubletter inte finns
            --
            -- select * from insikt.FCObject_ÄTA_Kostnader where Property_KostnaderID = 52 and Property_ÄTAID = 133
            -- Kontrollera unikhet för en property i en tabell
            if exists (
                select 1
                from insikt.FCObject_ÄTA_Kostnader
                where
                    (
                        [ID] <> @ID
                        or @ID is null
                    )
                    and Property_KostnaderID = @KostnaderID -- Propertyn som ska vara unik
                    and Property_ÄTAID = @ÄTAID -- Lägg till fler villkor för unik kombination
            )
            begin
                set @Status = -1
                set @Message = 'ÄTA:n för denna Kostnadsrad finns redan (den kan vara inaktiv). Välj en annan ÄTA.'
            end
        end
    else if @EventName like '%ed'
        begin
            --
            -- Changed
            --

            -- 
            -- Om ÄTA Kostnader har ändrats så uppdatera Kostnader med en kommaseparerad lista av ÄTA:or som är kopplade till Kostnaden 
            --
            exec [dbo].[ETL_FCObject_ÄTA_Kostnader]
                @Type = null
                ,@ParamList = null
                ,@ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @KostnaderID

            
            --
            -- Skicka över Kostnader till ÄTA-rader
            --
            exec [dbo].[ETL_FCObject_ÄTA_Kostnader_ToRelated]
                @Type = null
                ,@ParamList = null
                ,@ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @KostnaderID

            print 'FCObject is changed (or created)'
        end
  
    SELECT
        Status = @Status
        ,Message = @Message
  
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
