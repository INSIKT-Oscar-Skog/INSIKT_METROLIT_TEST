


CREATE procedure [dbo].[ETL_FCObject_JusteradProjektKalkyl]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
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
	
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'ETL FCObject Justerad Projekt Kalkyl'
			,@Description = ''

	-- select * from [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl where FCProjectID = 390

	-- TEST declare @ObjectReferenceID int = 86192

	declare @IncUpdate int = [app].[CheckParamType](isnull(@Type, 'Full'), 'Incupdate')
	declare @FCProjectID int = null

	if @IncUpdate = 1
	begin
		select
			@FCProjectID = t.FCProjectID
		-- select *
		from 
			[dbo].[FCProject_TriggerIncUpdateEvent_JusteradProjektKalkyl] t
	end

	select
		[ID]                        = justProjKalkyl.[ID]
		,[FCObjectID]               = justProjKalkyl.[FCObjectID]
		,[FCProjectID]              = justProjKalkyl.[FCProjectID]
		,[FCVersionID]              = justProjKalkyl.[FCVersionID]
		,[Property_Mängd]           = justProjKalkyl.[Property_Mängd]
		,[Property_Just_Mängd]      = isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Spill, 0)
		,[Property_Totaltid]        = isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Tid, 0)
		,[Property_Arbetskostnad]   = isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Tid, 0) * fcp.Timpris
		,[Property_Materialkostnad] = isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Spill, 0) * isnull(justProjKalkyl.Property_Material, 0)
		,[Property_UE_kostnad]      = isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_UE, 0)
		,[Property_Summa]           = (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Tid, 0) * fcp.Timpris)
									+ (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Spill, 0) * isnull(justProjKalkyl.Property_Material, 0))
									+ (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_UE, 0))
									+ (isnull(justProjKalkyl.Property_Mängd, 0) * isnull(justProjKalkyl.Property_Övrigt, 0))
	into #FCObject_JusteradProjektKalkyl
	from 
		insikt.FCObject_JusteraProjektKalkyl justProjKalkyl
		inner join dw.base_FCProject fcp
			on fcp.FCProjectID = justProjKalkyl.FCProjectID
		inner join insikt.FCProject_Versions fpv
			on fpv.FCProjectID = justProjKalkyl.FCProjectID 
			and fpv.FCVersionID = justProjKalkyl.FCVersionID
			and fpv.ProcessIsWriteEnabled = 1
	where
		isnull(justProjKalkyl.IsDeleted, 0) = 0
		and (
			(@IncUpdate = 1 and justProjKalkyl.FCProjectID = @FCProjectID)
			or
			(
				isnull(@IncUpdate, 0) <> 1
				and (
					justProjKalkyl.ID = @ObjectReferenceID
					or @ObjectReferenceID is null
				)
			)
		)
		-- and fcp.Timpris is not null -- Tror inte denna är relevant är timpris null så blir den null i budgeten också. Vi vill inte exkludera dessa poster.

	-- select FCObjectID, FCProjectID, FCVersionID from #FCObject_JusteradProjektKalkyl  f
	-- group by FCObjectID, FCProjectID, FCVersionID
	-- having count(*) > 1
	-- select * from #FCObject_JusteradProjektKalkyl f where fcprojectid = 8 and FCVersionID = 1006
	
		
	exec app.SyncTable
		@SourceTable = '#FCObject_JusteradProjektKalkyl'
		,@TargetTable = 'insikt.FCObject_JusteraProjektKalkyl'
		,@DeleteMode = 3 -- 3 = InsertUpdate utan delete
		,@JoinColumns = 'FCObjectID, FCProjectID,FCVersionID'

	if @IncUpdate = 1
	begin
		-- Vi kör triggerincupdate event här för att få över förändringar till kalkylen. bc\triandori
		insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,FCVersionID,ProcessAdd_Budget)
		select distinct FCProjectID, FCVersionID, 1 from #FCObject_JusteradProjektKalkyl
	end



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

