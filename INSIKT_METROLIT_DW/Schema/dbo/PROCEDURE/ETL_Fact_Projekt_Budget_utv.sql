SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [dbo].[ETL_Fact_Projekt_Budget_utv]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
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
			,@EventTitle = 'ETL_Fact_Projekt_Budget_utv'
			,@Description = ''

	

	--drop table if exists #Combo
	--drop table if exists #Fact_Projekt_Budget

	--declare @ObjectReferenceID int = null--6551
	--declare @FCProjectID int = 9--9
	--declare @FCVersionID int = 1000--1000

	create table #Combo(
		FCProjectID int
		,FCVersionID int
		,KontoID int
		,FCObjectRadID int)

	if exists (select 1 from insikt.FCObject_JusteraProjektKalkyl where FCProjectID = @FCProjectID and FCVersionID = @FCVersionID) and @ObjectReferenceID is null
	begin
		insert into #Combo(
		FCProjectID
		,FCVersionID
		,KontoID
		,FCObjectRadID)
		select
			FCProjectID = f.FCProjectID
			,FCVersionID = f.FCVersionID
			,KontoID = isnull(f.Property_Kontomappning,-1)
			,FCObjectRadID = f.ID
		from insikt.FCObject_JusteraProjektKalkyl f
		where
			f.FCProjectID = @FCProjectID
			and f.FCVersionID = @FCVersionID
	end
	
	
			
	if @ObjectReferenceID is not null
	begin
		insert into #Combo(
		FCProjectID
		,FCVersionID
		,KontoID
		,FCObjectRadID)
		select
			FCProjectID = f.FCProjectID
			,FCVersionID = f.FCVersionID
			,KontoID = isnull(f.Property_Kontomappning,-1)
			,FCObjectRadID = f.ID
		from insikt.FCObject_JusteraProjektKalkyl f
		where
			f.ID = @ObjectReferenceID
	end

		

	
	
	declare @TargetFilter nvarchar(1000) =
		concat_ws
		(
			' or '
			,nullif(concat_ws(' and ', 'FCProjectID = ' + cast(@FCProjectID as nvarchar(500)), 'FCVersionID = ' + cast(@FCVersionID as nvarchar(500))),'')
			,iif(@ObjectReferenceID is not null, 'exists (
				select 1 
				from #Fact_Projekt_Budget src
				where
					src.[FCProjectID] = [dw].[fact_Projekt_Budget].[FCProjectID]
					and src.[FCVersionID] = [dw].[fact_Projekt_Budget].[FCVersionID]
					and src.[FCObjectRadID] = [dw].[fact_Projekt_Budget].[FCObjectRadID]
				)', null)
		)

	

	
	  
	  select
		FCProjectID			= f.FCProjectID
		,FCVersionID		= f.FCVersionID
		,KontoID			= c.KontoID		
		,Belopp				= cast(IIF(ISNULL(f.[IsDeleted], 0) = 0, f.[Property_Summa],0) as decimal (28,8))
		,FCObjectRadID		= f.ID
		into #Fact_Projekt_Budget
		--select * 
	from
	 [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl f
		inner join #Combo c on
				c.FCProjectID = f.FCProjectID
				and c.FCVersionID = f.FCVersionID
				--and c.KontoID = f.Property_Kontomappning
				and c.FCObjectRadID = f.ID


	--select * from #Combo

	--select * from #Fact_Projekt_Budget

	


		exec app.SyncTable
			@SourceTable  = '#Fact_Projekt_Budget'
			,@TargetTable = '[dw].[fact_Projekt_Budget]'
			,@TargetFilter = @TargetFilter
			,@DeleteMode  = 1 


		-- #### för testning
		-- ####
		--select * from dw.fact_JusteraProjektKalkyler_Kopia_UTV
		--where FCObjectRadID = 5032

		--select * from [dw].[fact_JusteraProjektKalkyler_Kopia_UTV_FactCDC]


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
