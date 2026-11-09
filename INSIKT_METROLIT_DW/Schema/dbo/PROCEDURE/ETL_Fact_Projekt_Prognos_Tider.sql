SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE procedure [dbo].[ETL_Fact_Projekt_Prognos_Tider]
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
			,@EventTitle = 'ETL_Fact_Projekt_Prognos_Tider'
			,@Description = ''

		declare @IncUpdate int = [app].[CheckParamType] (isnull(@Type, 'Full'), 'Incupdate')


		drop table if exists #combo
	    create table #Combo
	    (
		    [FCProjectID] int
		    ,primary key
		    (
			    [FCProjectID]
		    )
	    )

        ;with SourceCombos as
        (
            select distinct
                [FCProjectID] = f.FCProjectID
            from insikt.fcobject_tider f
            where
				@FCProjectID is null or FCProjectID = @FCProjectID
				and isnull(f.IsDeleted,0) = 0

			UNION
			 -- Lägg till huvudprojekten för de underprojekt som finns i källan
			select distinct
				[FCProjectID]  = fcp.HuvudFCProjectID
			from insikt.fcobject_tider f
				inner join dw.base_FCProject fcp on
					fcp.FCProjectID = f.FCProjectID
			where
				fcp.HuvudFCProjectID IS NOT NULL
				and (@FCProjectID is null or fcp.HuvudFCProjectID = @FCProjectID)
				and isnull(f.IsDeleted,0) = 0


		),EventTrigger as

		(
		select distinct
			[FCProjectID] = triggerEvent.FCProjectID
		from dbo.FCProject_TriggerIncUpdateEvent_TriggerEvent_Prognos_Tider triggerEvent
			inner join SourceCombos src on
				src.FCProjectID = triggerEvent.FCProjectID

		)

		insert into #Combo
		(
			[FCProjectID]
		)
		select
			[FCProjectID] = f.FCProjectID
		from
			SourceCombos f
		where
			@Incupdate = 0
		union
		select
			[FCProjectID] = et.FCProjectID
		from EventTrigger et
		where
			@Incupdate = 1

	
		select
			FCProjectID = f.FCProjectID
			,Referensnyckel = f.Referensnyckel
			,KontoID = f.KontoID
			,TBelopp = f.TBelopp
		into #fact_Projekt_Prognos_Tider 
		from dw.fact_Projekt_Prognos_Tider_Sourceview f
		inner join #Combo c on
			c.FCProjectID = f.FCProjectID
	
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
				@key = N'Disable:fact_Projekt_Prognos_Tider_FactCDC', 
				@value = 1; -- 1 = Disable; NULL/0 = Enabled

		end
		declare @RowsAffected int = 0
		exec @RowsAffected = app.SyncTable 
			@SourceTable = '#fact_Projekt_Prognos_Tider'
			,@TargetTable = 'dw.fact_Projekt_Prognos_Tider'
			,@TargetFilter = 'exists (
								select 1 
								from #Combo src 
								where 
									src.[FCProjectID] = [dw].[fact_Projekt_Prognos_Tider].[FCProjectID]
					
								)'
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
				@key = N'Disable:fact_Projekt_Prognos_Tider_FactCDC', 
				@value = 0; -- 1 = Disable; NULL/0 = Enabled
		end



		if @TranCount = 0 commit tran	
		
	exec app.LogEventStop @EventIDStack = @EventIDStack out
	--Stop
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
