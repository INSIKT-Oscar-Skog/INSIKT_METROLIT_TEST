SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[FCObject_EventValidation_Dagbok_Arbete]
(
    @EventName nvarchar(50)
	,@ID int 
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Benämning nvarchar(3000) = NULL
    ,@Status int = NULL
    ,@Notering nvarchar(3000) = NULL
    ,@Datum int = NULL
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
    declare @LogDescription nvarchar(max)
    select @LogDescription =
        '@EventName = ''' + @EventName + ''''
		+ iif(@ID is null, N'', N', @ID = ' + cast(@ID as nvarchar(max)))
        + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + cast(@FCObjectID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Benämning is null, N'', N', @Benämning = ' + '''' + cast(@Benämning as nvarchar(max)) + '''')
        + iif(@Status is null, N'', N', @Status = ' + cast(@Status as nvarchar(max)))
        + iif(@Notering is null, N'', N', @Notering = ' + '''' + cast(@Notering as nvarchar(max)) + '''')
        + iif(@Datum is null, N'', N', @Datum = ' + cast(@Datum as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'FCObject_EventValidation_Dagbok_Arbete'
            ,@Description = @LogDescription
  
    declare
        @StatusCheck int = 1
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
                    dbo.FCObject_Arbete_ElementView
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
            print 'FCObject is changed (or created)'
        end
      
  
    SELECT
        Status = @StatusCheck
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
