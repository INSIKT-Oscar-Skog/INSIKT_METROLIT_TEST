SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Betalplan_Prestationsbunden]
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
			,@EventTitle = 'ETL InitVersion Projekt Fact Projekt Betalplan Prestationsbunden'
			,@Description = ''

  

	--declare @FCProjectID int = 8
	--		,@FCVersionID int = 1006

	

	declare @PrevFCVersionID int = 
	(
		select 
			[PrevFCVersionID]
			-- select * 
		from [insikt].[FCProject_Versions]
		where 
			[FCProjectID] = @FCProjectID
	)

	
	-- för att kopiera värdena till nästa version.
	select
		FCProjectID = f.FCProjectID
		,FCVersionID = @FCVersionID
		,BetalplanRadID = f.BetalplanRadID
		,MonthID = f.MonthID
		,PlanningAmount = f.PlanningAmount
		,AuditUser = concat_ws(': ', 'Init planningversion fgversion', cast(@PrevFCVersionID as nvarchar(20)))
		,AuditTime = GETDATE()
		,ExistsInWriteTable = 0
		,IncUpdate = 1
		,RowTypeID = 201
		-- select *
	into #fact_Projekt_Betalplan_Planning
	from
		dw.fact_Projekt_Betalplan_Planning_sum f
	where
		f.FCProjectID = @FCProjectID
		and f.FCVersionID = @PrevFCVersionID


		exec sys.sp_set_session_context
				@key = N'DEF:[dw].[fact_Projekt_Betalplan_Planning_Sum].[RowTypeID]',
				@value = 201;

		exec [app].[SyncTable]
			@SourceTable = '#fact_Projekt_Betalplan_Planning'
			,@TargetTable = '[dw].[fact_Projekt_Betalplan_Planning_Sum]'
			,@JoinColumns = 'FCProjectID, FCVersionID, BetalplanRadID, MonthID'
			,@DeleteMode = 1
			,@TargetFilter = 
				'exists (
					select
						1
					from #fact_Projekt_Betalplan_Planning src
					where
						src.[FCProjectID] = [dw].[fact_Projekt_Betalplan_Planning_Sum].[FCProjectID]
						and src.[FCVersionID] = [dw].[fact_Projekt_Betalplan_Planning_Sum].[FCVersionID]
					)'


		update f
		set f.ExistsInWriteTable = 0
		from dw.fact_Projekt_Betalplan_Planning f
		where
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @PrevFCVersionID

		delete f
		from [dbo].[WriteTable_Fact_Betalplan_Planning_WithTrigger] f
		where 
			f.FCProjectID_1 = @FCProjectID
			and f.FCVersionID_2 = @PrevFCVersionID

		-- triggerincupdateevent på utilities för den styr månaderna i betalplanen.
		insert into [dbo].[FCProject_TriggerIncUpdateEvent](FCProjectID,ProcessAdd_Utilities)
		select 
			  FCProjectID = @FCProjectID
			  ,ProcessAdd_Utilities = 1

  -- KommentarsHelvetet



	declare @writeAbleColumn nvarchar(max) = '[Planeringsperiod].[År - Månad].[Månad].&[209910]'

	drop table if exists #CellComment
	drop table if exists #pivotCellComment
	drop table if exists #CellCommentIDToCopy
	drop table if exists #CommentsToCopy
	drop table if exists #NewCellComment
	
	select
		CellCommentID
	into #CellComment
	from
	 [INSIKT_METROLIT_SYS].dbo.CellCommentDimension
	where
		FullMemberName = @writeAbleColumn


	select
		CellCommentID = d.CellCommentID
		,Projektplanering = max(case when dimensionName = 'Projektplanering' then ElementKey end)
		,ProjektPlaneringsVersion = max(case when dimensionName = 'Projektplaneringsversion' then ElementKey end)
		-- select *
	into #pivotCellComment
	from
	 [INSIKT_METROLIT_SYS].dbo.CellCommentDimension d
		inner join #CellComment c on c.CellCommentID = d.CellCommentID
	group by d.CellCommentID

		
	select 
		CellCommentID
	into #CellCommentIDToCopy
	from #pivotCellComment
	where Projektplanering = @FCProjectID and ProjektPlaneringsVersion = @PrevFCVersionID

	select
		CellCommentID
		,CompanyID
		,FCTypeID
		,ReportID
		,CellCommentTypeID
	into #CommentsToCopy
	from
	 [INSIKT_METROLIT_SYS].dbo.CellComment c
		inner join #CellCommentIDToCopy cID  on
				cID.CellCommentID = c.ID


	declare @InsertedCellComment table
	(
		[CellCommentID] int
		,[PrevCellCommentID] int
	)
	
	
	merge into [INSIKT_METROLIT_SYS].dbo.CellComment as target 
	using #CommentsToCopy as source
	on 1 = 0
	when not matched then 
		insert ([CompanyID], [FCTypeID], [ReportID], [CellCommentTypeID])
		values (source.[CompanyID],source.[FCTypeID], source.[ReportID], source.[CellCommentTypeID])
	output
		inserted.[ID] as CellCommentID  
		,source.[CellCommentID] as PrevCellCommentID 
	into @InsertedCellComment ([CellCommentID], [PrevCellCommentID]);


	--

	select 
		* 
	into #NewCellComment
	from 
		@InsertedCellComment



	-- här kan vi tjonga in i dw tabellen copiedcomments.
		







	insert into [INSIKT_METROLIT_SYS].[dbo].[CellCommentValue]
	           ([CellCommentID]
	           ,[MultipleChoiceID]
	           ,[CreatedBy]
	           ,[CreatedDate]
	           ,[BitValue]
	           ,[DateValue]
	           ,[TextValue])
	select
		CellCommentID = new.CellCommentID -- DVS NYA CELLCOMMENT ID 
		,MultipleChoiceID = c.MultipleChoiceID
		,CreatedBy = c.CreatedBy
		,CreatedDate = c.CreatedDate
		,BitValue = c.BitValue
		,DateValue = c.DateValue
		,TextValue = c.TextValue
	from
	 [INSIKT_METROLIT_SYS].dbo.CellCommentValue c
		inner join #NewCellComment new on
				new.PrevCellCommentID = c.CellCommentID
	

	insert into [INSIKT_METROLIT_SYS].[dbo].[CellCommentDimension]
	           ([CellCommentID]
	           ,[DimensionName]
	           ,[HierarchyName]
	           ,[FullMemberName]
	           ,[ElementKey]
	           ,[CellCommentTypeID])
	select
		CellCommentID = new.CellCommentID -- DVS NYA CELLCOMMENT ID 
		,DimensionName = cd.DimensionName
		,HierarchyName = cd.HierarchyName
		,FullMemberName = case when  DimensionName = 'Projektplaneringsversion' 
								then '[Projektplaneringsversion].[Lista].[Planeringsversion].&[' + CAST(@FCVersionID AS nvarchar(10))+ ']'
								else cd.FullMemberName
								end
		,ElementKey		= case when DimensionName = 'Projektplaneringsversion' then cast(@FCVersionID as nvarchar(10)) else cd.ElementKey end
		,CellCommentTypeID = cd.CellCommentTypeID
		-- select * 
	from
	 [INSIKT_METROLIT_SYS].dbo.CellCommentDimension cd
		inner join #NewCellComment new on
			new.PrevCellCommentID = cd.CellCommentID

	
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
