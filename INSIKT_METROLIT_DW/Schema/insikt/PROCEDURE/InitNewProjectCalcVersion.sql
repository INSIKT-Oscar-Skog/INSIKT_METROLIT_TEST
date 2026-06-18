SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ==========================================================================================
-- Author:		TRIMMA Aff�rsutveckling AB
-- Description:	Procedur f�r att kopiera inmatade belpp i writebacken f�r nya projektkalkylversioner
-- ==========================================================================================
-- TODO: Namngivning
CREATE procedure [insikt].[InitNewProjectCalcVersion]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	
	-- Procedurspecifika parametrar
	,@VersionID int
	,@ProjectID int 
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
			,@EventTitle = 'Init New Project Calc Version'
			,@Description = 'Initiera ny projektkalkylversion'

	-- declare @OldVersionID int
	-- select @OldVersionID = PreviousBudgetID from [INSIKT_METROLIT_SYS].[dbo].FCVersion
	-- where ID = @VersionID
	declare @FCProjectID int = @ProjectID

	declare @OldVersionID int = 
	(
		select 
			[PrevFCVersionID]
		from [insikt].[FCProject_Versions]
		where 
			[FCProjectID] = @FCProjectID
	)	

	--------------------------------------------------------------------------
	-- Kopierar inmatade belopp i faktatabellen
	--------------------------------------------------------------------------	
		insert into dw.[fact_Projekt_Planning]
		   (
			[FCProjectID]
			,[FCVersionID]
			,[KontoID]
			,[Kalkyl]
			,[Klar]
			,[AuditUser]
			,[AuditTime]
			,[ExistsInWriteTable]
			,[IncUpdate]
			,[RowTypeID]
		   )


		select
			[f].[FCProjectID]
			,[FCVersionID] = @VersionID
			,[f].[KontoID]
			,[f].[Kalkyl]
			,[f].[Klar]
			,[AuditUser] = -1
			,[AuditTime] = getutcdate()
			,[ExistsInWriteTable] = 0
			,[IncUpdate] = 1
			,[RowTypeID] = 101
		from
			dw.fact_Projekt_Planning_Sum f
		where
			f.FCProjectID = @ProjectID
			and f.FCVersionID = @OldVersionID

	insert into dw.[fact_Projekt_Projektkalkyl_Periodisering_Planning]
		(
			[FCProjectID],
			[FCVersionID],
			[KontoID],
			[Periodiseringsmetod],
			[Startdatum],
			[Slutdatum],
			[AuditUser],
			[AuditTime],
			[ExistsInWriteTable],
			[IncUpdate],
			[RowTypeID]
		)
		select
			[f].[FCProjectID],
			[FCVersionID] = @VersionID,
			[f].[KontoID],
			[f].[Periodiseringsmetod],
			[f].[Startdatum],
			[f].[Slutdatum],
			[AuditUser] = -1,
			[AuditTime] = getutcdate(),
			[ExistsInWriteTable] = 0,
			[IncUpdate] = 1,
			[RowTypeID] = 101
		from
			dw.fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum f
		where
			f.FCProjectID = @ProjectID
			and f.FCVersionID = @OldVersionID

		insert into dw.[fact_Projekt_Periodisering_Planning]
		(
			[FCProjectID],
			[FCVersionID],
			[MonthID],
			[KontoID],
			[PeriodiseratBelopp],
			[AuditUser],
			[AuditTime],
			[ExistsInWriteTable],
			[IncUpdate],
			[IncUpdateAnalysis],
			[RowTypeID]
		)
		select
			[f].[FCProjectID],
			-- [f].[FCVersionID],
			[FCVersionID] = @VersionID,
			[f].[MonthID],
			[f].[KontoID],
			[f].[PeriodiseratBelopp],
			[AuditUser] = -1,
			[AuditTime] = getutcdate(),
			[ExistsInWriteTable] = 0,
			[IncUpdate] = 1,
			[IncUpdateAnalysis] = 1,
			[RowTypeID] = 101
		from dw.fact_Projekt_Periodisering_Planning_Sum f
		where
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @OldVersionID


		exec [dbo].[ETL_Fact_Projekt_Utfall]
				@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack
				-- ,@FCProjectID = @FCProjectID

		exec [dbo].[ETL_Fact_Projekt_Utfall_Fryst]
				@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack
				-- ,@FCProjectID = @FCProjectID
			--
			--  ETL_Fact_Projekt_Utilities
			--  Säkerställer att start och slutdatum är uppdaterat
			--
		exec [dbo].[ETL_Fact_Projekt_Utilities]
				@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack
				-- ,@FCProjectID = @FCProjectID


		-- --- Betalplan 
		-- exec [dbo].[ETL_Fact_Projekt_Betalplan_Calc]
		-- 		@Type = @Type
		--         ,@ParamList = @ParamList
		--         ,@ParentEventID = @EventIDStack

		-- exec [dbo].[ETL_Fact_Projekt_Betalplan_Tidsbunden]
		-- 		@Type = @Type
		--         ,@ParamList = @ParamList
		--         ,@ParentEventID = @EventIDStack

		--   ----- Budget
		-- exec [dbo].[ETL_Fact_Projekt_Budget]
		-- 		@Type = @Type
		--         ,@ParamList = @ParamList
		--         ,@ParentEventID = @EventIDStack

		----- Inköp
		-- exec [dbo].[ETL_Fact_Projekt_Inköp]
		-- 		@Type = @Type
		--         ,@ParamList = @ParamList
		--         ,@ParentEventID = @EventIDStack

		/* ----- Justerad Projekt Kalkyl
		exec [dbo].[ETL_Fact_Projekt_JusteradProjektKalkyl]
				@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack */



		exec [dbo].[ETL_Fact_Projekt_Periodisering_Calc]
				@Type = @Type
				,@ParamList = @ParamList
				,@ParentEventID = @EventIDStack
				-- ,@FCProjectID = @FCProjectID

		
		-- SELECT 
		--    @VersionID,
		--    [FCProjectID], 
		 
		-- 	[KontoID],
		-- 		   [Kalkyl], 
		--    [AuditUser],
		--    [AuditTime],
		--    0 as [ExistsInWriteTable],
		--    0 as [IncUpdate],
		--    [RowTypeID]
 
			 
		-- FROM dw.[fact_Projekt_Planning]
		-- 	where	
		-- 		FCProjectID = @ProjectID and
		-- 		FCVersionID = @OldVersionID 

	

/*
	--------------------------------------------------------------------------
	-- Flytta kommentarer
	--------------------------------------------------------------------------
	EXEC	 [INSIKT_METROLIT_SYS].[dbo].[support_CopyCommentsToNewVersion]
				@VersionDimensionName = 'Projektplaneringsversion'
				@OldElementKey = @OldVersionID,
				@NewElementKey = @VersionID,
				@FCType = 1337

	
*/

	/* K3

		-- Kopiera K3-information
		declare @newCalcProcessId int
		declare @oldConfId int
		select @newCalcProcessId = ID from [INSIKT_METROLIT_SYS].[dbo].FCProjectCalcProcess 
			where 
				FCProjectID = @ProjectID AND FCVersionID = @NewVersionID
		select @oldConfId = c.ID from [INSIKT_METROLIT_SYS].[dbo].FCProjectCalcProcess  p
			inner join [INSIKT_METROLIT_SYS].k3.ComponentConfiguration c on p.ID = c.FCProjectCalcProcessID
		where p.FCProjectID = @ProjectID AND p.FCVersionID = @NewVersionID - 1

		--select @newCalcProcessId, @oldConfId

		EXEC [INSIKT_METROLIT_SYS].k3.[Support_CopyK3Configuration] @oldConfId, null, @newCalcProcessId

		-- Kopiera writebackdata f�r K3
		insert into WriteTable_Fact_Project_K3...(...)
		select ..., @NewVersionID, ...
		from WriteTable_Fact_Project_K3...
		where FCProjectID_5 = @ProjectID and ID_6 = @NewVersionID - 1
	
	*/
							
	exec app.LogEventStop @EventIDStack = @EventIDStack out
	-- Stop
	--------------------------------------------------------------------------
	
end try
begin catch	
	--
	-- Rulla tillbaka eventualla transaktioner startade i den h�r procedurn och logga fel.
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end catch


GO
