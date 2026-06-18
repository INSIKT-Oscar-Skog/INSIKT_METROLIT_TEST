SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Betalplan_Tidsbunden
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 23
*/
CREATE procedure [insikt].[FCObject_EventValidation_Betalplan_Tidsbunden]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCProjectID int = NUll
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Nr int = NULL
    ,@Namn nvarchar(3000) = NULL
    ,@Belopp float = NULL
    ,@InnehålletBelopp float = NULL
    ,@FaktureratBelopp float = NULL
    ,@Datum datetime = NULL,@ParentEventID int = null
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
        + iif(@FCProjectID is null, N'', N', @FCProjectID = ' + cast(@FCProjectID as nvarchar(max)))
        + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + cast(@FCObjectID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Nr is null, N'', N', @Nr = ' + cast(@Nr as nvarchar(max)))
        + iif(@Namn is null, N'', N', @Namn = ' + '''' + cast(@Namn as nvarchar(max)) + '''')
        + iif(@Belopp is null, N'', N', @Belopp = ' + cast(@Belopp as nvarchar(max)))
        + iif(@InnehålletBelopp is null, N'', N', @InnehålletBelopp = ' + cast(@InnehålletBelopp as nvarchar(max)))
        + iif(@FaktureratBelopp is null, N'', N', @FaktureratBelopp = ' + cast(@FaktureratBelopp as nvarchar(max)))
        + iif(@Datum is null, N'', N', @Datum = ' + '''' + convert(nvarchar(max), @Datum, 121) + '''')
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Betalplan_Tidsbunden'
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
 
            
            --
            -- Verifiera så att dubletter inte finns
            --
            -- Kontrollera unikhet för namn 
            if exists (
                select 1
                -- select *
                from insikt.FCObject_Betalplan_Tidsbunden
                where
                    (
                        [ID] <> @ID
                        or @ID is null
                    )
                    and Datum = @Datum -- Propertyn som ska vara unik
                    and FCProjectID = @FCProjectID -- Unikhet inom projekt
            )
            begin
                set @Status = -1
                set @Message = 'Ett med samma datum finns redan. (Den kan vara avaktiverad).'
            end

            -- Kontrollera unikhet för namn 
            if exists (
                select 1
                -- select *
                from insikt.FCObject_Betalplan_Tidsbunden
                where
                    (
                        [ID] <> @ID
                        or @ID is null
                    )
                    and Namn = @Namn -- Propertyn som ska vara unik
                    and FCProjectID = @FCProjectID -- Unikhet inom projekt
            )
            begin
                set @Status = -1
                set @Message = 'Ett med samma namn finns redan. (Den kan vara avaktiverad).'
            end
        end
    else if @EventName like '%ed'
        begin
            --
            -- Changed
            --
            print 'FCObject is changed (or created)'
            
            if @EventName = 'FCObject_Inserted'
                begin
                    update bt
                    set bt.Nr = (select isnull(max(Nr), 0) + 1 from insikt.FCObject_Betalplan_Tidsbunden where FCProjectID = @FCProjectID)
                    from insikt.FCObject_Betalplan_Tidsbunden bt
                    where bt.ID = @ID
                end


            ------------------------------------------------------------------
            -- Kör procedurer
            ------------------------------------------------------------------
            -- Allt ska skötas i denna procedur så att det sker i rätt ordning och att OnCubeUpdated_WaitFor_IncUpdate kan användas för att vänta in att allt är klart i analys innan nästa steg i processen sker.
            exec [dbo].[ETL_Fakturaunderlag_Betalplan]
                @Type = 'Incupdate'
                ,@ParentEventID = @ParentEventID
                ,@FCProjectID = @FCProjectID -- Körning på ett specifikt projekt, null för alla projekt
                ,@FCVersionID = @FCVersionID -- Körning på en specifik version, null för alla versioner


            exec [dbo].[ETL_Fact_Projekt_Betalplan_Tidsbunden]
                @ParentEventID = @ParentEventID
                ,@FCProjectID = @FCProjectID -- Körning på ett specifikt projekt, null för alla projekt

            
            exec [insikt].[OnCubeUpdated_WaitFor_IncUpdate] 
                @EventID = 46, -- Vänta tills Betalplan Tidsbunden i analys har processats in
                @FCTypeID = 23 -- Betalplan Tidsbunden ID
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
