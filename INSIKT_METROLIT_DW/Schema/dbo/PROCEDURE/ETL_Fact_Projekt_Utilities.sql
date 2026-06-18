SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- select 1
-- select * from app.DbSchemaLog
-- ==========================================================================================
--
--
-- ==========================================================================================
CREATE procedure [dbo].[ETL_Fact_Projekt_Utilities]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCProjectID int = null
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
			,@EventTitle = 'ETL Fact Projekt Utilities'
			,@Description = ''

    declare @IncUpdate int = app.CheckParamType(isnull(@Type, 'Full'), 'Incupdate')

	;with IncUpdate as
	(
		select distinct
			[FCProjectID] = f.FCProjectID
			,[IncUpdate] = 1
		from dbo.FCProject_TriggerIncUpdateEvent_TriggerEvent_Utilities f
	)
	select distinct
		[FCProjectID] = calcProcess.FCProjectID
		,[FCVersionID] = calcProcess.FCVersionID
		,[PrevFCVersionID] = calcProcess.PrevFCVersionID
	into #Combo  --select *
	from insikt.FCProject_Versions_CalcProcess calcProcess
		left join IncUpdate i on
			i.FCProjectID = calcProcess.FCProjectID
	where
		calcProcess.ProcessIsWriteEnabled = 1
		and
		(
			@IncUpdate = 0
			or i.IncUpdate = 1
			or calcProcess.FCProjectID = @FCProjectID
		)

	select
		[FCProjectID] = f.FCProjectID
		,[FCVersionID] = f.FCVersionID
		,[MonthID] = MAX(f.MonthID)
	into #FCProjectLastUtfallMonth
	from #Combo combo
		inner join dw.fact_Projekt_Utfall_Fryst f on 
			f.FCProjectID = combo.FCProjectID
	group by
		f.FCProjectID
		,f.FCVersionID


		-- select * from dw.fact_Projekt_Utilities

	select
		[FCProjectID] = combo.FCProjectID
		,[FCVersionID]  = combo.FCVersionID
		,[PrevFCVersionID] = combo.PrevFCVersionID
		,[FCProjectStartMonthID] = fcp.StartMonthID 
		,[FCProjectStartWritabilityMonthID] = iif(fcp.StartMonthID > app.MonthID(app.GetDateID(GETDATE())),fcp.StartMonthID, app.MonthID(app.GetDateID(dateadd(mm, 1, GETDATE()))))
		-- SQL Server 2022+ kan lösa det med greatest
		-- ,[FCProjectStartWritabilityMonthID] = GREATEST(fcp.StartMonthID,app.MonthID(app.GetDateID(dateadd(mm, 1, GETDATE()))))
		,[FCProjectEndMonthID] = fcp.EndMonthID
		,[LastUtfallMonthID] = lu.MonthID
	into #fact_Projekt_Utilities
	from #Combo combo
		inner join dw.base_FCProject fcp on 
			fcp.FCProjectID = combo.FCProjectID
		left join #FCProjectLastUtfallMonth lu on
			lu.FCProjectID = combo.FCProjectID
			and lu.FCVersionID = combo.FCVersionID

	exec app.SyncTable
		@SourceTable = '#fact_Projekt_Utilities'
		,@TargetTable = 'dw.fact_Projekt_Utilities'
		,@DeleteMode = 1
		,@TargetFilter = 
			'exists (
				select 1 
				from #fact_Projekt_Utilities src
				where
					src.FCProjectID = dw.fact_Projekt_Utilities.FCProjectID
					and src.FCVersionID = dw.fact_Projekt_Utilities.FCVersionID
				)'
	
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
