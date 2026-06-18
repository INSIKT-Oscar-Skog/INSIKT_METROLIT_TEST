SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE procedure [insikt].[Action_FCObject_Budget] (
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
		

	-- TEST
	-- declare 
	-- 	@Elementkey int = 8
	-- 	,@ID int = 36513





	declare @Konto int = (
		select
			Property_Kontomappning
		from
			insikt.FCObject_JusteraProjektKalkyl
			where ID = @ID
	)
	-- select @Konto as KontoValue
	
	if @Konto is null
		begin
			set @EventStatus = -1
			set @EventMessage = 'Ingen konto satt på objektet. Ingen delning genomförd.'
			
		end
	else 
		begin

			drop table if exists #delning
			select 
				*
			into #delning
			-- select *
			from insikt.FCObject_JusteraProjektKalkyl
			where
				Property_Konto_Delning = 1
				and FCProjectID = @Elementkey
			-- select * from #delning


			update #delning
			set Property_Kontomappning = @Konto
				,Property_Konto_Delning = 0

			-- select * from #delning


			exec app.SyncTable
					@SourceTable = '#delning'
					,@TargetTable = 'insikt.FCObject_JusteraProjektKalkyl'
					,@DeleteMode = 3 -- 3 = InsertUpdate utan delete


			insert into [dbo].[FCProject_TriggerIncUpdateEvent]
			(
				FCProjectID
				,FCVersionID
				,ProcessAdd_Budget
			)
			select distinct
				FCProjectID
				,FCVersionID
				,ProcessAdd_Budget = 1
			from
				#delning f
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
