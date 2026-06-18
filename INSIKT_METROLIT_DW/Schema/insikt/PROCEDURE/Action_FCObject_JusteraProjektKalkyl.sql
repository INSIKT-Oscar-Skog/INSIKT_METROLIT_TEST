SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE procedure [insikt].[Action_FCObject_JusteraProjektKalkyl] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@Elementkey int,
		@FCVersionID int,
		@UserID int
			
	)
	
	as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @ParentEventID int = null
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount


begin try
	--------------------------------------------------------------------------
	-- Start
	--------------------------------------------------------------------------
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'Action_FCObject_JusteraProjektKalkyl'
			,@Description = ''


	declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = 'OK'
		

	----
	--drop table if exists #combo
	--drop table if exists #kontomappning



	/*

	select
		*
	into #what
	from
		insikt.FCObject_JusteraProjektKalkyl
	where
		Property_Klarmarkerad = 1

	
	declare @Konto int = (
	select
		Property_Konto
	from
		insikt.FCObject_JusteraProjektKalkyl
		where ID = @ID )

	update w
	set w.Property_Konto = @Konto
		,w.Property_Klarmarkerad = 0
	from #what w


	synca 
	exec app.SyncTable
			@SourceTable = '#what'
			,@TargetTable = 'insikt.FCObject_JusteraProjektKalkyl'
			,@DeleteMode = 3 -- 3 = InsertUpdate utan delete
			,@JoinColumns = 'FCObjectID,FCProjectID,FCVersionID'
	





	*/

	select
			KontoID = Property_Kontomappning
			,Benämning = Property_Benämning
			,Kategori = Property_Kategori
	into #combo
	from
		insikt.FCObject_JusteraProjektKalkyl
		where ID = @ID --8219 -- @ID

	declare @KontoID int = (select KontoID from #combo)

	select
		ID		    = f.ID
		,FCObjectID = f.FCObjectID
		,FCProjectID = f.FCProjectID
		,FCVersionID = f.FCVersionID
		,Property_Benämning
		,Property_Kategori
		,Property_Kontomappning = @KontoID--isnull(Property_KontoMappning,c.KontoID)
	into #kontomappning
	-- select * 
	from
		insikt.FCObject_JusteraProjektKalkyl f
		inner join #combo c on
				c.Benämning = f.Property_Benämning
				and c.Kategori = f.Property_Kategori
	where
		f.FCProjectID = @Elementkey
		and f.FCVersionID = @FCVersionID
		and f.ID <> @ID

	

	exec app.SyncTable
			@SourceTable = '#kontomappning'
			,@TargetTable = 'insikt.FCObject_JusteraProjektKalkyl'
			,@DeleteMode = 3 -- 3 = InsertUpdate utan delete
			,@JoinColumns = 'FCObjectID,FCProjectID,FCVersionID' -- varför joinar jag inte på id bara för? bc\triandori




	insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,FCVersionID,ProcessAdd_Budget)
	select distinct
		FCProjectID
		,FCVersionID
		,ProcessAdd_Budget = 1
	from
		#kontomappning f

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
