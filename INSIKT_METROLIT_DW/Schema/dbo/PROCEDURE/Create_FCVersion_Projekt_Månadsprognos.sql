SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[Create_FCVersion_Projekt_Månadsprognos] 
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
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
          ,@EventTitle = 'Create FCVersion Projekt Månadsprognos'
          ,@Description = ''


	/* 
	
		FCVersionTypes:
		Prognos (månad) FCVersionTypeID = 8
		Prognos (kvartal) FCVersionTypeID = 9. Dom ska inte ha kvartals

		FCVersionCategory:
		Projektprognos FCVersionCategoryID = 5



	*/

	declare @NuvarandeMånadsprognos int
			,@NästaMånadsprognos int
	
	select
		@NuvarandeMånadsprognos = [app].[MonthID]([app].[GetDateID](GETDATE())) 
		,@NästaMånadsprognos = [app].[MonthID]([app].[DateAddMonth]([app].[GetDateID](GETDATE()), 1)) 

	
	
	if not exists (
		select top 1 1 
		from [INSIKT_METROLIT_SYS].[dbo].[FCVersion]
		where 
			[PeriodMonth] = @NästaMånadsprognos
			and [Type] = 8 -- Prognos (månad)
			and [FCVersionCategoryID] = 5 -- Projektprognos
	)
	begin

		declare @FCVersionID int
				,@FCVersionName varchar(50)
				,@FCVersionDescription varchar(50)
				,@FCVersionFiscalYear int
				,@FCVersionPreviousFiscalYear int
				,@FCVersionPreviousBudgetID int
				,@FCVersionPreviousPreviousBudgetID int
				,@FCVersionPreviousYear int
				,@FCVersionPrevPreviousYear int
				,@FCVersionMonth int
				,@FCVersionPeriodMonth int 
				,@FCVersionType int
				,@FCVersionCategory int
				,@OriginVersionID int
				,@MaxFCVersionID int

		
		select @MaxFCVersionID =  max(ID) + 1 from [INSIKT_METROLIT_SYS].[dbo].[FCVersion] -- tror det här är mer säkert än att köra group by på ett where villkor?
	

		select
			@FCVersionID = @MaxFCVersionID --MAX(fcv.[ID]) + 1 
			,@FCVersionName = 
				'Månadsprognos P' 
				+ CAST([app].[Month](@NästaMånadsprognos * 100 + 1)  as nvarchar(50))
				+ ' '
				+ CAST([app].[Year](@NästaMånadsprognos * 100 + 1) as nvarchar(50))
			,@FCVersionFiscalYear = [app].[Year](@NästaMånadsprognos * 100 + 1)
			,@FCVersionPreviousFiscalYear = prevfcv.[FiscalYear]
			,@FCVersionPreviousBudgetID = prevfcv.[ID]
			,@FCVersionPreviousPreviousBudgetID = prevfcv.[OriginVersionID]
			,@FCVersionPreviousYear = prevfcv.[FiscalYear]
			,@FCVersionPrevPreviousYear = prevprevfcv.[FiscalYear]
			,@FCVersionMonth = [app].[Month](@NästaMånadsprognos * 100 + 1)
			,@FCVersionPeriodMonth = @NästaMånadsprognos
			,@FCVersionType = 8	--  Prognos (månad)
			,@FCVersionCategory = 5 --Projektprognos
			,@OriginVersionID = prevfcv.[ID]
		-- select * 
		  from [INSIKT_METROLIT_SYS].[dbo].[FCVersion] fcv
			left join [INSIKT_METROLIT_SYS].[dbo].[FCVersion]  prevfcv on --[INSIKT_METROLIT_SYS].[dbo].[FCVersion]
				prevfcv.[PeriodMonth] = @NuvarandeMånadsprognos
				and prevfcv.[Type] = 8
			left join [INSIKT_METROLIT_SYS].[dbo].[FCVersion]  prevprevfcv on --[INSIKT_METROLIT_SYS].[dbo].[FCVersion]
				prevprevfcv.[ID] = prevfcv.[OriginVersionID]
				and prevprevfcv.[Type] = 8
	

			
		insert into [INSIKT_METROLIT_SYS].[dbo].[FCVersion]
		(
			[ID]
			,[Name]
			,[Description]
			,[FiscalYear]
			,[IsBudget]
			,[IsActiveBudget]
			,[IsActivePrognos]
			,[PreviousBudgetID]
			,[PreviousPrognosID]
			,[PrevPreviousBudgetID]
			,[PreviousYear]
			,[PrevPreviousYear]
			,[Month]
			,[PeriodMonth]
			,[CompanyCode]
			,[Type]
			,[IDWithinType]
			,[CreatedBy]
			,[CreatedDate]
			,[Attribute1]
			,[Attribute2]
			,[Attribute3]
			,[NrOfLockedPeriods]
			,[ModifiedBy]
			,[ModifiedDate]
			,[FCVersionCategoryID]
			,[SortOrder]
			,[IsDeleted]
			,[OpenForSuperUsers]
			,[OnlyAvailableToSuperUsers]
			,[OriginVersionID]

		)

		select
			[ID] = @FCVersionID
			,[Name] = @FCVersionName
			,[Description] = null
			,[FiscalYear] = @FCVersionFiscalYear
			,[IsBudget] = 0
			,[IsActiveBudget] = 1
			,[IsActivePrognos] = 1
			,[PreviousBudgetID] = @FCVersionPreviousBudgetID
			,[PreviousPrognosID] = @FCVersionPreviousBudgetID
			,[PrevPreviousBudgetID] = @FCVersionPreviousPreviousBudgetID
			,[PreviousYear] = @FCVersionPreviousYear
			,[PrevPreviousYear] = @FCVersionPrevPreviousYear
			,[Month] = @FCVersionMonth
			,[PeriodMonth] = @FCVersionPeriodMonth
			,[CompanyCode] = 1
			,[Type] = @FCVersionType
			,[IDWithinType] = @FCVersionMonth
			,[CreatedBy] = -1
			,[CreatedDate] = GETUTCDATE()
			,[Attribute1] = CAST(@FCVersionPeriodMonth as nvarchar(50))
			,[Attribute2] = @FCVersionName
			,[Attribute3] = null
			,[NrOfLockedPeriods] = null
			,[ModifiedBy] = null
			,[ModifiedDate] = null
			,[FCVersionCategoryID] = @FCVersionCategory
			,[SortOrder] = null
			,[IsDeleted] = 0
			,[OpenForSuperUsers] = 0
			,[OnlyAvailableToSuperUsers] = 0
			,[OriginVersionID] = @OriginVersionID

	

		
		-- eftersom vi skapar dessa automatiskt så måste vi koppla ihop det med fctypen.

		insert into [INSIKT_METROLIT_SYS].dbo.FCVersionFCTypeRelation
		values(@FCVersionID,2)



		-- Behöver vi ens det här? Vi ska ju bara skapa upp kalkylversionen. metrolit initierar kalkylen via insikt.
		-- FCVersion_INserted kallar på fcversion_updated. Den är totalt onödig i det här fallet då vi sätter ju alla delar redan?
	

		--exec [insikt].[FCVersion_Inserted] 
		--	@EventName = 'CreateNewFCVersion Projekt Månadsprognos'
		--	,@FCVersionID = @FCVersionID
		--	,@CompanyID = 1
		--	,@FiscalYear = @FCVersionFiscalYear
		--	,@Type = 2
		--	,@OriginVersionID = @OriginVersionID
		--	,@FCCategoryID = 1 -- Månadsprognos
		--	,@PeriodMonth = @FCVersionPeriodMonth
		--	,@PreviousBudgetID = null
		--	,@PreviousPrognosID = null
		--	,@UserID = null
		--	,@ParentEventID = @ParentEventID


		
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
  

GO
