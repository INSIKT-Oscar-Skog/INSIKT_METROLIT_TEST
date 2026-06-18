SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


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

	
	declare @Incupdate int = app.CheckParamType(isnull(@Type, 'Full'), 'Incupdate')

	;with IncUpdate as
	(
		select distinct
			FCProjectID
			,FCVersionID
			,IncUpdate = 1
		-- select *
		from
			dbo.FCProject_TriggerIncUpdateEvent_ProcessAdd_Budget
	)

	select
		FCProjectID			= f.FCProjectID
		,FCVersionID		= f.FCVersionID
		,KontoID			= isnull(f.Property_Kontomappning,-1)-- byt ut till detta sen så tjongar vi in ej angivet för rader utan konton 
		,Belopp				= sum(cast(iif(isnull(f.[IsDeleted], 0) = 0, isnull(f.[Property_Summa],0),0) as decimal (28,8)))
	into #Fact_Projekt_Budget
		--select * 
	from
		insikt.FCObject_JusteraProjektKalkyl f
		left join IncUpdate i on
			f.FCProjectID = i.FCProjectID
			and f.FCVersionID = i.FCVersionID
	where
		@IncUpdate = 0
		or i.IncUpdate = 1
		or
		(
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @FCVersionID
		)
	group by
		f.FCProjectID
		,f.FCVersionID
		,Property_Kontomappning
		
		-- select * from #Fact_Projekt_Budget
	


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

GO
