SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--
-- Eventhantering för FCObject: ÄTA Tider
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent '[INSIKT_METROLIT_SYS]', 34
*/
CREATE procedure [insikt].[FCObject_EventValidation_ÄTA Tider]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@TiderID int = NULL
    ,@ÄTAID int = NULL,@ParentEventID int = null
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
        + iif(@TiderID is null, N'', N', @TiderID = ' + cast(@TiderID as nvarchar(max)))
        + iif(@ÄTAID is null, N'', N', @ÄTAID = ' + cast(@ÄTAID as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ÄTA Tider'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'
  
      
    if @EventName like '%ing'
        begin
            --
            -- Chaging
            --
            print 'FCObject is about to be changed (or created)'
 
            /*
            --
            -- Verifiera så att dubletter inte finns
            --
            if exists
            (          
                select 1
                from
                    dbo.FCObject_ÄTA_Tider_ElementView
                where
                    <Kolumn som anses vara primärnyckel> = @<Kolumn som anses vara primärnyckel>
                    and FCObjectID <> @FCObjectID
            )
                select
                     @Status = -1
                    ,@Message = 'Kombinationen finns redan (den kan vara avaktiverad).'
            */
        end
    else if @EventName like '%ed'
        begin
            --
            -- Changed
            --

                     
            -- Om ÄTA Kostnader har ändrats så uppdatera Kostnader med en kommaseparerad lista av ÄTA:or som är kopplade till Kostnaden 
            --
            exec [dbo].[ETL_FCObject_ÄTA_Tider]
                @Type = null
                ,@ParamList = null
                ,@ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @TiderID



            --
            -- Skicka över tider till ÄTA-rader
            --
            exec [dbo].[ETL_FCObject_ÄTA_Tider_ToRelated]
                @Type = null
                ,@ParamList = null
                ,@ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @TiderID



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
