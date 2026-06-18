SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Periodisering_Planning]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCVersionID int
	,@FCProjectID int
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
			,@EventTitle = 'ETL InitVersion Projekt Fact Projekt Periodisering Planning'
			,@Description = ''

   


   -- utkast på init periodiseringen bc/triandori
   -- vi kopierar projektkalkyl periodisering (den som har periodiseringmetod per konto) och sedan kopierar vi projekt periodisering. Dessa triggar sen calc proccen så den beräknas automatiskt.



	drop table if exists #ProjektKalkylPeriodisering
	--declare @FCProjectID int = 8
	--declare @FCVersionID int = 1001

	declare @PrevFCVersionID int = 
	(
		select 
			[PrevFCVersionID]
		from [insikt].[FCProject_Versions]
		where 
			[FCProjectID] = @FCProjectID
	)

	select
		FCProjectID
		,FCVersionID = @FCVersionID
		,KontoID		
		,Periodiseringsmetod
		,Startdatum
		,Slutdatum
		,[AuditUser] = 'init projektkalkyl periodisering'
		,[AuditTime] = GETUTCDATE()
		,[ExistsInWriteTable] = 0
		,[IncUpdate] = 1
		,[RowTypeID] = 250
		into #ProjektKalkylPeriodisering
		--select *
	from
		dw.fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum f
		where
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @PrevFCVersionID



	

	exec [app].[SyncTable]
		@SourceTable = '#ProjektKalkylPeriodisering'
		,@TargetTable = '[dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum]'
		,@JoinColumns = 'FCProjectID, FCVersionID, KontoID'
		,@DeleteMode = 1
		,@TargetFilter = 
			'exists (
				select
					1
				from #ProjektKalkylPeriodisering src
				where
					src.[FCProjectID] = [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum].[FCProjectID]
					and src.[FCVersionID] = [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum].[FCVersionID]
				)'

	select
		FCProjectID = f.FCProjectID
		,FCVersionID = @FCVersionID
		,MonthID	= f.MonthID
		,KontoID	= f.KontoID
		,PeriodiseratBelopp = f.PeriodiseratBelopp
		,[AuditUser] = 'Test init periodisering'
		,[AuditTime] = GETUTCDATE()
		,[ExistsInWriteTable] = 0
		,[IncUpdate] = 1
		,[RowTypeID] = 220
		into #projektPeriodisering
		-- select * 
	from
		dw.fact_Projekt_Periodisering_Planning_Sum f
		where 
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @PrevFCVersionID
	

   
	exec [app].[SyncTable]
		@SourceTable = '#projektPeriodisering'
		,@TargetTable = '[dw].[fact_Projekt_Periodisering_Planning_Sum]'
		,@JoinColumns = 'FCProjectID, FCVersionID,MonthID, KontoID'
		,@DeleteMode = 1
		,@TargetFilter = 
			'exists (
				select
					1
				from #projektPeriodisering src
				where
					src.[FCProjectID] = [dw].[fact_Projekt_Periodisering_Planning_Sum].[FCProjectID]
					and src.[FCVersionID] = [dw].[fact_Projekt_Periodisering_Planning_Sum].[FCVersionID]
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
