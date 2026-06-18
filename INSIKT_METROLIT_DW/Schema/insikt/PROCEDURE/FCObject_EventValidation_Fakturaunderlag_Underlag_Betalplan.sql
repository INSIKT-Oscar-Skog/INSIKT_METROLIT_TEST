SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Fakturaunderlag_Underlag_Betalplan
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 24
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlag_Underlag_Betalplan]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCProjectID int = NULL
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Namn nvarchar(3000) = NULL
    ,@Belopp float = NULL
    ,@InnehålletBelopp float = NULL
    ,@FaktureratBelopp float = NULL
    ,@Datum datetime = NULL
    ,@FakturaunderlagstatusID int = NULL
    ,@Klar bit = NULL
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
        + iif(@FCProjectID is null, N'', N', @FCProjectID = ' + cast(@FCProjectID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Namn is null, N'', N', @Namn = ' + '''' + cast(@Namn as nvarchar(max)) + '''')
        + iif(@Belopp is null, N'', N', @Belopp = ' + cast(@Belopp as nvarchar(max)))
        + iif(@InnehålletBelopp is null, N'', N', @InnehålletBelopp = ' + cast(@InnehålletBelopp as nvarchar(max)))
        + iif(@FaktureratBelopp is null, N'', N', @FaktureratBelopp = ' + cast(@FaktureratBelopp as nvarchar(max)))
        + iif(@Datum is null, N'', N', @Datum = ' + '''' + convert(nvarchar(max), @Datum, 121) + '''')
        + iif(@FakturaunderlagstatusID is null, N'', N', @FakturaunderlagstatusID = ' + cast(@FakturaunderlagstatusID as nvarchar(max)))
        + iif(@Klar is null, N'', N', @Klar = ' + cast(@Klar as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Fakturaunderlag_Underlag_Betalplan'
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
                    dbo.FCObject_Fakturaunderlag_Underlag_Betalplan_ElementView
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

            -- Ändra Faktura statusen
            update UB
            set [FakturaunderlagstatusID] = iif(@Klar = 1, 2, 1) -- Om klarmarkerad så sätt fakturaunderlagstatus till "Klar för fakturering" annars "Under arbete"
            from 
                [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] UB
            where
                UB.[ID] = @ID

            -- Markera rader i betalplan som readonly i det fall att underlaget är klarmarkerat
            update bt
            set bt.IsReadOnly = fu.Klar -- Markera raden som readonly i det fall att den är klarmarkerad i underlaget
            -- select *
            from 
                [insikt].[FCObject_Betalplan_Tidsbunden] bt
                inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] fu on 
                    try_cast(fu.BetalplanReferensID as int) = bt.ID
            where
                fu.ID = @ID

            -- Ändra så att i Betalplan - Prestationsbunden så låses perioden i det fall att underlaget är klarmarkerat och låses upp i det fall att underlaget är avklarmarkerat

            insert into [dw].[fact_Projekt_Betalplan_Planning_Sum]
            (
                [FCProjectID]
                ,[FCVersionID]
                ,[BetalplanRadID]
                ,[MonthID]
                ,[PlanningAmount]
                ,[ExistsInWriteTable]
                ,[IncUpdate]
                ,[RowTypeID]
            )
            select
                [FCProjectID] = b.[FCProjectID]
                ,[FCVersionID] = b.[FCVersionID]
                ,[BetalplanRadID] = -1 -- Skrivbarhetsrad i det fall att det är klarmarkerat eller inte 
                ,[MonthID] = b.[MonthID]
                ,[PlanningAmount] = iif(@Klar = 1, 1, -1) -- Låser perioden eller låser upp perioden beroende på om det är klarmarkerat eller inte
                ,[ExistsInWriteTable] = 0 -- Finns inte i write table
                ,[IncUpdate] = 1
                ,[RowTypeID] = 201 -- Betalplan
            -- select *
            from 
                [dw].[fact_Projekt_Betalplan_Planning_Sum] b -- Tabell som används för att låsa upp eller låsa perioden i betalplanen i det fall att det är klarmarkerat eller inte
                inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] fu on 
                    fu.BetalplanReferensID = concat(b.FCProjectID, ':', b.FCVersionID, ':', b.MonthID) -- Bygg unikt ID baserat på projekt, version och månad
            where
                fu.ID = @ID
                -- and 
            group by
                b.[FCProjectID]
                ,b.[FCVersionID]
                ,b.[MonthID]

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
