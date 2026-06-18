SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--
-- Eventhantering för FCObject: ÄTA-Be
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent INSIKT_METROLIT_SYS, 2
*/

CREATE procedure [insikt].[FCObject_EventValidation_JusteradProjektKalkyl]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
	,@FCObjectTypeID int = NULL
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Namn nvarchar(3000) = NULL
	,@ParentEventID int = null
    ,@KontoMappning int = null
    ,@Old_KontoMappning int = null
	,@UE decimal(28,8) = NULL
	,@Old_UE decimal(28,8) = NULL
	,@Summa decimal(28,8) = NULL
	,@Old_Summa decimal(28,8) = NULL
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
	
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Justerad Projektkalkyl'
            ,@Description = @LogDescription
  
    declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = 'OK'


	declare @ObjectReferenceID int
	select
		@ObjectReferenceID = @ID



    drop table if exists insikt.xxxx_UpdatedParam
    select
        FCObjectRadID = @ID
		,EventName = @EventName
        ,FCObjectID = @FCObjectID
        ,FCVersionID  = @FCVersionID 
        ,KontoMappning = @KontoMappning
        ,Old_KontoMappning = @Old_KontoMappning
		,UE = @UE
		,Old_UE = @Old_UE
		,Summa = @Summa
		,Old_Summa = @Old_Summa
    into insikt.xxxx_UpdatedParam
      


	if @EventName like '%ing'
	begin
	    --
	    -- Chaging
	    --
	    print 'FCObject is about to be changed (or created)'
	
	   
	end
	else if @EventName like '%ed'
	begin
		print 'FCObject %ed event'

        if @EventName = 'FCObject_Inserted'
        begin
            update f
            set f.Property_Skapad = getdate()
            from insikt.FCObject_JusteraProjektKalkyl f
            where f.ID = @ObjectReferenceID
        end

        if @EventName = 'FCObject_Updated'
        begin
            update f
            set f.Property_Uppdaterad = getdate()
            from insikt.FCObject_JusteraProjektKalkyl f
            where f.ID = @ObjectReferenceID
        end

        -- har lagt till den här nu som uppdaterar fcobjektet korrekt// bc\triandori
        exec [dbo].[ETL_FCObject_JusteradProjektKalkyl] 
            @ObjectReferenceID = @ObjectReferenceID

        -- Vi kör triggerincupdate event här för att få över förändringar till kalkylen. bc\triandori
        insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,FCVersionID,ProcessAdd_Budget)
        values (@ElementKey, @FCVersionID, 1)


	
	end
       
    select
        Status = @EventStatus
        ,Message = @EventMessage
  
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
