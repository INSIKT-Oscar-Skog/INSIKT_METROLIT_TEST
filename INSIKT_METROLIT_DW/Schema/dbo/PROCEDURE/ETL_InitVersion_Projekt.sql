SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_InitVersion_Projekt]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCVersionID int
	,@FCProjectID int
	,@CopyComments bit = 1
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
			,@EventTitle = 'ETL InitVersion Projekt'
			,@Description = ''

	declare @OldFCVersionUniqueName nvarchar(500)
			,@NewFCVersionUniqueName nvarchar(500)
			,@FCVersionDimensionName nvarchar(255)
			,@OldFCVersionElementKey nvarchar(50)
			,@NewFCVersionELementKey nvarchar(50)
			,@OptionalFilterUniqueName nvarchar(500) 
			,@OptionalFilterDimension nvarchar(500)
			,@OptionalFilterElementKey nvarchar(50)
			,@OptionalDimensionName1 nvarchar(500)
			,@OptionalDimensionOldUniqueName1 nvarchar(500)
			,@OptionalDimensionNewUniqueName1 nvarchar(500)
			,@OptionalDimensionOldElementKey1 nvarchar(50)
			,@OptionalDimensionNewElementKey1 nvarchar(50)


	-----------------------------------------------------
	--- Init av ny projektversion
	-----------------------------------------------------
	/*

		Räkna utfall fryst via ETL_Fact_Projekt_Utfall_Fryst för den nya versionen
		Räkna om Utilities för den nya versionen

		Kopiera via ETL-procedurer följande tabeller:
			dw.fact_Projekt_Planning
			dw.fact_Projekt_Periodisering

			-- prestationsbunden betalplan
			-- ätor
			-- justerad budget
			-- inköp

			kommentarer kopieras via support_CopyCommentsToNewVersion men funkar evt direkt med koden nedan
			säkerställ att copydetails = 1

	*/

	------------------------------------------------------
	--- Kalkyl
	------------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Planning]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID

	-- exec [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Kalkyl_Calc]
	-- 	@Type = @Type
	-- 	,@ParamList = @ParamList
	-- 	,@ParentEventID = @ParentEventID
	-- 	,@FCVersionID = @FCVersionID
	-- 	,@FCProjectID = @FCProjectID

	-----------------------------------------------------
	-- ÄTA
	-----------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_FCObject_ÄTA]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID
	insert into [dbo].[FCProject_TriggerIncUpdateEvent]
	(
		[FCProjectID]
		,[FCVersionID]
		,[ProcessAdd_ÄTA]
	)
	values(@FCProjectID, @FCVersionID, 1)


	-----------------------------------------------------
	-- Inköp
	-----------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_FCObject_Inköp]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID
	insert into [dbo].[FCProject_TriggerIncUpdateEvent]
	(
		[FCProjectID]
		,[FCVersionID]
		,[ProcessAdd_Inköp]
	)
	values(@FCProjectID, @FCVersionID, 1)

	-- select * from [dbo].[FCProject_TriggerIncUpdateEvent_ProcessAdd_Inköp]
	-- select * from insikt.FCObject_Inköp

	-- update insikt.FCObject_Inköp
	-- set Property_Kalkyl = 900.00000000
	-- where ID = 956

	-- select * from insikt.FCObject_Inköp
	-- select * from insikt.FCObject_Inköp_rader


	-----------------------------------------------------
	-- Budget
	-----------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_FCObject_JusteradProjektKalkyl]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID

	insert into [dbo].[FCProject_TriggerIncUpdateEvent]
	(
		[FCProjectID]
		,[FCVersionID]
		,[ProcessAdd_Budget]
	)
	values(@FCProjectID, @FCVersionID, 1)

	

	-----------------------------------------------------
	-- Räkna om Utfall fryst
	-----------------------------------------------------
	-- exec [dbo].[ETL_Fact_Projekt_Utfall_Fryst]
	-- 	@Type = @Type
	-- 	,@ParamList = @ParamList
	-- 	,@ParentEventID = @ParentEventID
	-- 	-- ,@FCVersionID = @FCVersionID
	-- 	,@FCProjectID = @FCProjectID
	
	-- insert into [dbo].[FCProject_TriggerIncUpdateEvent]
	-- (
	-- 	[FCProjectID]
	-- 	,[FCVersionID]
	-- 	,[P]
	-- )

	-----------------------------------------------------
	-- Sätt parameterar för nya versionen 
	-----------------------------------------------------
	exec [dbo].[ETL_Fact_Projekt_Utilities]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		--,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID

	------------------------------------------------------
	--- Periodisering
	------------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Periodisering_Planning]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID

	-----------------------------------------------------
	-- Betalplan prestationsbunden
	-----------------------------------------------------
	exec [dbo].[ETL_InitVersion_Projekt_Fact_Projekt_Betalplan_Prestationsbunden]
		@Type = @Type
		,@ParamList = @ParamList
		,@ParentEventID = @ParentEventID
		,@FCVersionID = @FCVersionID
		,@FCProjectID = @FCProjectID

	-- Något måste processa betalplanen efter detta?
	

	-----------------------------------------------------
	--- Ladda om Periodisieringar för nya versionen
	-----------------------------------------------------
	-- Verkar inte behövas då det räknas i ETL_InitVersion_Projekt_Fact_Projekt_Periodisering_Planning
	-- exec [dbo].[ETL_Fact_Projekt_Periodisering_Calc]
	-- 	@Type = @Type
	-- 	,@ParamList = @ParamList
	-- 	,@ParentEventID = @ParentEventID
	-- 	,@FCVersionID = @FCVersionID
	-- 	,@FCProjectID = @FCProjectID


	-----------------------------------------------------
	--- Ladda om Nuvarande Version för projekt
	-----------------------------------------------------
	-- Kolla om detta behövs implementeras?
	-- exec [dbo].[ETL_Fact_Projekt_NuvarandeVersion]
	-- 	@Type = @Type
	-- 	,@ParamList = @ParamList
	-- 	,@ParentEventID = @ParentEventID
	-- 	,@FCProjectID = @FCProjectID

	


	-- if @CopyComments = 1
	-- begin

	-- 	--declare @FCVersionID int = 1000, @FCProjectID int = 1
	-- 	select
	-- 		@OldFCVersionUniqueName = '[Projektplaneringsversion].[FCVersionID].&[' + CAST(originVersion.[ID] as nvarchar(50)) + ']'
	-- 		,@NewFCVersionUniqueName = '[Projektplaneringsversion].[FCVersionID].&[' + CAST(fcv.[ID] as nvarchar(50)) + ']'
	-- 		,@FCVersionDimensionName = 'Projektplaneringsversion'
	-- 		,@OldFCVersionElementKey = CAST(originVersion.[ID] as nvarchar(50))
	-- 		,@NewFCVersionELementKey = CAST(fcv.[ID] as nvarchar(50))
	-- 		,@OptionalFilterUniqueName = '[Planeringsprojekt].[FCProjectID].&[' + CAST(@FCProjectID as nvarchar(50)) + ']'
	-- 		,@OptionalFilterDimension = 'Planeringsprojekt'
	-- 		,@OptionalFilterElementKey = CAST(@FCProjectID as nvarchar(50))
	-- 		,@OptionalDimensionName1 = 'Planeringsperiod'
	-- 		,@OptionalDimensionOldUniqueName1 = '[Planeringsperiod].[Redovisningsår-Period].[Redovisningsår].&[' + CAST(originVersion.[FiscalYear] as nvarchar(50)) + ']'
	-- 		,@OptionalDimensionNewUniqueName1 = '[Planeringsperiod].[Redovisningsår-Period].[Redovisningsår].&[' + CAST(fcv.[FiscalYear] as nvarchar(50)) + ']'
	-- 		,@OptionalDimensionOldElementKey1 = CAST(originVersion.[FiscalYear] as nvarchar(50))
	-- 		,@OptionalDimensionNewElementKey1 = CAST(fcv.[FiscalYear] as nvarchar(50))
	-- 	from [INSIKT_SYS].[dbo].[FCVersion] fcv
	-- 		inner join [INSIKT_SYS].[dbo].[FCVersion] originVersion on 
	-- 			originVersion.[ID] = fcv.[OriginVersionID]
	-- 	where
	-- 		fcv.[ID] = @FCVersionID

	-- 	if @OldFCVersionUniqueName is not null
	-- 	begin

	-- 		exec [INSIKT_SYS].[dbo].[support_CopyCommentsToNewVersion] 
	-- 			@OldVersionUniqueName = @OldFCVersionUniqueName
	-- 			,@NewVersionUniqueName = @NewFCVersionUniqueName
	-- 			,@fcTypeID = 2 --Projekt
	-- 			,@VersionDimensionName = @FCVersionDimensionName
	-- 			,@OldVersionElementKey = @OldFCVersionElementKey
	-- 			,@NewVersionElementKey = @NewFCVersionElementKey
	-- 			,@OptionalFilterUniqueName = @OptionalFilterUniqueName
	-- 			,@OptionalFilterDimension = @OptionalFilterDimension
	-- 			,@OptionalFilterElementKey = @OptionalFilterElementKey
	-- 			,@OptionalDimensionName1 = @OptionalDimensionName1
	-- 			,@OptionalDimensionOldUniqueName1 = @OptionalDimensionOldUniqueName1
	-- 			,@OptionalDimensionNewUniqueName1 = @OptionalDimensionNewUniqueName1
	-- 			,@OptionalDimensionOldElementKey1 = @OptionalDimensionOldElementKey1
	-- 			,@OptionalDimensionNewElementKey1 = @OptionalDimensionNewElementKey1
	-- 			,@CopyDetails = 1

	-- 	end
	-- end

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
