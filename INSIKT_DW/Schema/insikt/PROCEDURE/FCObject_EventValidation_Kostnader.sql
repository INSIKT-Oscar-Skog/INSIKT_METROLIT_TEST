
--
-- Eventhantering för FCObject: Kostnader
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 31
*/
CREATE procedure [insikt].[FCObject_EventValidation_Kostnader]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@ResurstypID int = NULL
    ,@Old_ResurstypID int = null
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
        + iif(@ResurstypID is null, N'', N', @ResurstypID = ' + cast(@ResurstypID as nvarchar(max)))
        + iif(@Old_ResurstypID is null, N'', N', @Old_ResurstypID = ' + cast(@Old_ResurstypID as nvarchar(max)))


    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Kostnader'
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
                    set @Message = 'Borttagning av kostnad är inte tillåten.'
                end
        end
    else if @EventName like '%ed'
        begin
            --
            -- Changed
            --
            if (@Old_ResurstypID != @ResurstypID)
            begin


                -- Logik för när Resurstyp har ändrats
                declare
                    @UE_UE_INST int = 83
                    ,@Matrial int = 84
                    ,@Konsult int = 85
                    ,@Hjälpmedel int = 86

                update k
                set k.Property_Arvode = 
                    case 
                        -- MTRL
                        when @ResurstypID = 8 then isnull((select ppv.ValueNumeric from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] ppv where ppv.ProjectPropertyID = @Matrial and ppv.ProjectID = @ElementKey), 0) 
                        -- UE/UE INST
                        when @ResurstypID in (9, 10) then isnull((select ppv.ValueNumeric from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] ppv where ppv.ProjectPropertyID = @UE_UE_INST and ppv.ProjectID = @ElementKey), 0)
                        -- KNSL
                        when @ResurstypID = 12 then isnull((select ppv.ValueNumeric from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] ppv where ppv.ProjectPropertyID = @Konsult and ppv.ProjectID = @ElementKey), 0) 
                        -- HJÄLP
                        when @ResurstypID = 14 then isnull((select ppv.ValueNumeric from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] ppv where ppv.ProjectPropertyID = @Hjälpmedel and ppv.ProjectID = @ElementKey), 0)
                        else 0
                    end 
                from insikt.FCObject_Kostnader k
                where k.ID = @ID

                
                

            end
            -- select * from dw.base_Resurstyp

            -- Beräkningar och uppdateringar som behöver göras när en Kostnad ändras eller skapas.
            exec [dbo].[ETL_FCObject_Kostnader]
                @Type = null
                ,@ParamList = null
                ,@ParentEventID = @ParentEventID
                ,@ObjectReferenceID = @ID

            -- select * from insikt.FCObject_ÄTA_rader
            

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
  


