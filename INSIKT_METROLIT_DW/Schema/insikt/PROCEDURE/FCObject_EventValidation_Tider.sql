SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Eventhantering för FCObject: Tider
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent '[INSIKT_METROLIT_SYS]', 32
*/
CREATE procedure [insikt].[FCObject_EventValidation_Tider]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@DatumID int = NULL
    ,@AnställdID int = NULL
    ,@Löneart nvarchar(3000) = NULL
    ,@FakturaunderlagID nvarchar(3000) = NULL
    ,@Kategori nvarchar(3000) = NULL
    ,@Notering nvarchar(3000) = NULL
    ,@Antal float = NULL
    ,@Schablon float = NULL
    ,@Summa float = NULL
    ,@ÄTA_Lista nvarchar(3000) = NULL
    ,@Belopp float = NULL
    ,@KontoID int = NULL
    ,@Delning bit = NULL
    ,@Àpris float = NULL,@ParentEventID int = null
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
        + iif(@DatumID is null, N'', N', @DatumID = ' + cast(@DatumID as nvarchar(max)))
        + iif(@AnställdID is null, N'', N', @AnställdID = ' + cast(@AnställdID as nvarchar(max)))
        + iif(@Löneart is null, N'', N', @Löneart = ' + '''' + cast(@Löneart as nvarchar(max)) + '''')
        + iif(@FakturaunderlagID is null, N'', N', @FakturaunderlagID = ' + '''' + cast(@FakturaunderlagID as nvarchar(max)) + '''')
        + iif(@Kategori is null, N'', N', @Kategori = ' + '''' + cast(@Kategori as nvarchar(max)) + '''')
        + iif(@Notering is null, N'', N', @Notering = ' + '''' + cast(@Notering as nvarchar(max)) + '''')
        + iif(@Antal is null, N'', N', @Antal = ' + cast(@Antal as nvarchar(max)))
        + iif(@Schablon is null, N'', N', @Schablon = ' + cast(@Schablon as nvarchar(max)))
        + iif(@Summa is null, N'', N', @Summa = ' + cast(@Summa as nvarchar(max)))
        + iif(@ÄTA_Lista is null, N'', N', @ÄTA_Lista = ' + '''' + cast(@ÄTA_Lista as nvarchar(max)) + '''')
        + iif(@Belopp is null, N'', N', @Belopp = ' + cast(@Belopp as nvarchar(max)))
        + iif(@KontoID is null, N'', N', @KontoID = ' + cast(@KontoID as nvarchar(max)))
        + iif(@Delning is null, N'', N', @Delning = ' + cast(@Delning as nvarchar(max)))
        + iif(@Àpris is null, N'', N', @Àpris = ' + cast(@Àpris as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Tider'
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



            if @EventName = 'FCObject_Deleting'
                begin
                    set @Status = -1
                    set @Message = 'Borttagning av tider är inte tillåten.'
                end



 
            /*
            --
            -- Verifiera så att dubletter inte finns
            --
            if exists
            (          
                select 1
                from
                    dbo.FCObject_Tider_ElementView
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
