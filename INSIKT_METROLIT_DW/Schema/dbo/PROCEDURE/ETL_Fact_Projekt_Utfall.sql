SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--select top 20 * from app.eventlog order by 1 desc

-- ==========================================================================================
-- Author:		twoday INSIKT
-- Description:	Procedur för att ladda projektutfall
-- ==========================================================================================

-- ==========================================================================================

CREATE procedure [dbo].[ETL_Fact_Projekt_Utfall]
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
	declare @descriptionText nvarchar(max) = concat('FCProjectID (', coalesce(convert(varchar(max), @FCprojectID), '<All>'),')')

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'ETL_Fact_Projekt_Utfall'
			,@Description = @descriptionText

		declare @IncUpdate int = [app].[CheckParamType] (isnull(@Type, 'Full'), 'Incupdate')

		--
		--	Säkerställ att alla projekt som synkroniseras filtreras ut i @TargetTable via @TargetFilter
		--	Detta säkerställer att vi endast tar bort rader kopplat till våran källas FCProjectID (dvs ej längre giltiga kombinationer som t.ex. felaktigt kopplat projektnummer osv)
		--
		declare @TargetFilter nvarchar(1000) = 
		concat_ws
		(
			' or '
			,'FCProjectID = ' + cast(@FCProjectID as nvarchar(500))
			,iif(@IncUpdate = 1, 'exists(select 1 from #fact_Projekt_Utfall sync_src where sync_src.FCProjectID = dw.fact_Projekt_Utfall.FCProjectID)', null)
		)

		;with IncUpdate as
		(
			select distinct
				FCProjectID
				,IncUpdate = 1
			from
				dbo.FCProject_TriggerIncUpdateEvent_ProcessAdd_Utfall
		)
		select
			f.*
		into
			#fact_Projekt_Utfall
			--select *
		from
			dw.fact_Projekt_Utfall_SourceView f
			left join IncUpdate i on
				f.FCProjectID = i.FCProjectID			
		where
			@IncUpdate = 0 
			or i.IncUpdate = 1
			or f.FCProjectID = @FCProjectID
			
		if @TranCount = 0 begin tran

		--
		-- Om proceduren körs i fullständig omladdning så disablar vi cdc-triggern
		-- Process Full kommer köras i fullständig omladdning
		--
		-- Vid behov att köra fullständig omladdning med hjälp av cdc, kör etl med @Type = concat_ws(',', @Type, 'Incupdate')
		--
		if @IncUpdate = 0
		begin
			EXEC sys.sp_set_session_context 
				@key = N'Disable:fact_Projekt_Utfall_FactCDC', 
				@value = 1; -- 1 = Disable; NULL/0 = Enabled
		end

		declare @RowsAffected int = 0
		exec @RowsAffected = app.SyncTable 
			@SourceTable = '#fact_Projekt_Utfall'
			,@TargetTable = 'dw.fact_Projekt_Utfall'
			,@TargetFilter = @TargetFilter
			,@DeleteMode = 1 --1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted,  3 = Borttagna lämnas kvar (endast insert/update)
			,@Debug = 0

		declare @RowsAffectedDescription nvarchar(max) = concat('Rows updated: ', @RowsAffected)
		exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = '[app].[SyncTable]'
			,@Description = @RowsAffectedDescription

		exec app.LogEventStop @EventIDStack = @EventIDStack out

		if @IncUpdate = 0
		begin
			EXEC sys.sp_set_session_context 
				@key = N'Disable:fact_Projekt_Utfall_FactCDC', 
				@value = 0; -- 1 = Disable; NULL/0 = Enabled
		end

		if @TranCount = 0 commit tran	
		
	exec app.LogEventStop @EventIDStack = @EventIDStack out
	-- Stop
	--------------------------------------------------------------------------
	
end try
begin catch	
	--
	-- Rulla tillbaka eventualla transaktioner startade i den här proceduren och logga fel.
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end catch

GO
