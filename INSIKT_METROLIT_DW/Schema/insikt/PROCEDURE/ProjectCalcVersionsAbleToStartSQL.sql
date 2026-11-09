SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ==========================================================================================
-- Author:		Twoday INSIKT AB
-- Description:	
-- ==========================================================================================

CREATE procedure [insikt].[ProjectCalcVersionsAbleToStartSQL]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@fcTypeID int
	,@companyID int
	,@projectID int
	,@userID int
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
			,@EventTitle = 'ProjectCalcVersionsAbleToStartSQL'
			,@Description = 'ProjectCalcVersionsAbleToStartSQL'

	-- finns nu vid dev bara
	drop table if exists insikt.CurrentVersionStatus_Dev_Check
	select * into insikt.CurrentVersionStatus_Dev_Check from #CurrentVersionStatus 

	--declare @projectID int = 387

	----
	declare @allProcessesCompleted bit
    select @allProcessesCompleted = AllProcessesCompleted from #CurrentVersionStatus

	declare @nextVersionInLine int
    select @nextVersionInLine = [VersionID] from #CurrentVersionStatus where IsNextInLine = 1


	declare @versionToOpen int



	select @versionToOpen = min(startable.[FCVersionID])
	from [insikt].[ProjectCalcVersionAbleToStart] startable
		left join [insikt].[FCProject_Versions] active on 
			active.[FCVersionID] = startable.[FCVersionID]
			and active.[ProcessIsWriteEnabled] = 1
			and active.[FCProjectID] = @projectID
	where
		startable.[OpenFromDateID] <= [app].[GetDateID](GETDATE())
		and startable.[OpenToDateID] >= [app].[GetDateID](GETDATE())
		and active.[FCProjectID] is null



		--select * from [insikt].[ProjectCalcVersionAbleToStart]

	--select @versionToOpen
	--select * from [INSIKT_METROLIT_SYS].dbo.FCVersion

	if (@allProcessesCompleted = 1 or @versionToOpen is not null) -- or @versionToOpen is not null
	begin

		select
			[VersionID] = [FCVersionID]
		from [insikt].[ProjectCalcVersionAbleToStart]
		where
			FCVersionID = @versionToOpen -- testar det här för att kunna skapa nästa kalkyl. Eftersom vi inte har något bra intervall på fcversion nu så returnerar den flera versioner.
			--[OpenFromDateID] <= [app].[GetDateID](GETDATE())
			--and [OpenToDateID] >= [app].[GetDateID](GETDATE())

	end
	else
	begin
		 -- Måste klarmarkera samtliga innan vi går vidare
        select 
			 [VersionID] = null
			,[CanStart] = 0
			,[CanNotStartReason] = 'Det finns pågående versioner som behöver klarmarkeras'

	end
	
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
