

CREATE procedure [dbo].[ETL_Fact_Projekt_Budget]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	--,@ObjectReferenceID int = null  && Vi tar bort ObjectReferenceID och kör bara på incupdate tabellen istället.
	,@FCProjectID int = null
	,@FCVersionID int = null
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
			,@EventTitle = 'ETL_Fact_Projekt_Budget'
			,@Description = ''

	




	--drop table if exists #combo
	--drop table if exists #Fact_Projekt_Budget
	--declare @FCProjectID int = 8
	--declare @FCVersionID int = 1000
	--declare @Type nvarchar(4000) = 'Full'
	declare @Incupdate int = app.CheckParamType(isnull(@Type, 'Full'), 'Incupdate')
	
	drop table if exists #combo
	create table #Combo(
		FCProjectID int
		,FCVersionID int)
		--,KontoID int)

	insert into #Combo(FCProjectID,FCVersionID)
		select distinct
				FCProjectID = f.FCProjectID
				,FCVersionID = f.FCVersionID
				--,KontoID = isnull(f.Property_Kontomappning,
		from
			insikt.FCObject_JusteraProjektKalkyl f
			left join dbo.FCProject_TriggerIncUpdateEvent_JusteradProjektKalkyl trg on
					trg.FCProjectID = f.FCProjectID
					and trg.FCVersionID = f.FCVersionID
		where
			(
				f.FCProjectID = @FCProjectID 
				and f.FCVersionID = @FCVersionID 
				and @Incupdate = 0
			)
			or
			(
				@FCProjectID is null 
				and @FCVersionID is null
				and 
					(
					trg.ID is not null 
					or @Incupdate = 0
					)
			
			)
			
		


	
	  
	  select
		FCProjectID			= f.FCProjectID
		,FCVersionID		= f.FCVersionID
		,KontoID			= isnull(f.Property_Kontomappning,-1)-- byt ut till detta sen så tjongar vi in ej angivet för rader utan konton 
		,Belopp				= SUM(cast(IIF(ISNULL(f.[IsDeleted], 0) = 0, isnull(f.[Property_Summa],0),0) as decimal (28,8)))
		into #Fact_Projekt_Budget -- drop table #Fact_Projekt_Budget
		--select * 
	from
		INSIKT_METROLIT_DW.insikt.FCObject_JusteraProjektKalkyl f
		inner join #Combo c on
				c.FCProjectID = f.FCProjectID
				and c.FCVersionID = f.FCVersionID
		group by f.FCProjectID,f.FCVersionID, f.Property_Kontomappning
	--where f.Property_Kontomappning is not null
	


		declare @TargetFilter nvarchar(1000) =
		concat_ws
		(
			' or '
			,nullif(concat_ws(' and ', 'FCProjectID = ' + cast(@FCProjectID as nvarchar(500)), 'FCVersionID = ' + cast(@FCVersionID as nvarchar(500))),'')
			,iif(@IncUpdate = 1, 'exists (
				select 1 
				from #Fact_Projekt_Budget src
				where
					src.[FCProjectID] = [dw].[fact_Projekt_Budget].[FCProjectID]
					and src.[FCVersionID] = [dw].[fact_Projekt_Budget].[FCVersionID]
				)', null)
		)
	

	
	/* om incupdate = 0 så stäng av fact_cdc
	if @Incupdate = 0
	begin
		EXEC sys.sp_set_session_context 
		@key = N'Disable:dw.fact_Projekt_Budget_FactCDC', 
		@value = 1;
	end
	*/
	
	
		exec app.SyncTable
			@SourceTable  = '#Fact_Projekt_Budget'
			,@JoinColumns = 'FCProjectID,FCVersionID,KontoID'
			,@TargetTable = '[dw].[fact_Projekt_Budget]'
			,@TargetFilter = @TargetFilter
			,@DeleteMode  = 1

	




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
