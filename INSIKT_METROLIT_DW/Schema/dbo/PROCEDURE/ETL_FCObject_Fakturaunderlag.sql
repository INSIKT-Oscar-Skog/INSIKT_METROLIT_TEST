SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create procedure [dbo].[ETL_FCObject_Fakturaunderlag]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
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
			,@EventTitle = 'ETL FCObject Fakturaunderlag'
			,@Description = ''

 	select
		[ID] = fakturaunderlag.[ID]
		,[FCObjectID] = fakturaunderlag.[FCObjectID]
		,[ModifiedByUserID] = -1
	 	,[ModifiedDate] = GETUTCDATE()
		,[Property_Belopp_att_fakturera] = SUM(fakturaunderlagsrader.[Property_Belopp_att_fakturera])
	into #FCObject_Fakturaunderlag
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join [insikt].[FCProject_Versions] fcpv on 
			fcpv.[FCProjectID] = fakturaunderlag.[FCProjectID]
		left join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrader on 
			fakturaunderlagsrader.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
			and ISNULL(fakturaunderlagsrader.[IsDeleted], 0) = 0
	where
		fakturaunderlag.[Property_FakturaunderlagstatusID] = 1 --Öppen
		and 
		(
			fakturaunderlag.[ID] = @ObjectReferenceID
			or @ObjectReferenceID is null
		)
		and 
		(
			fakturaunderlag.[FCProjectID] = @FCProjectID
			or @FCProjectID is null
		)
	group by
		fakturaunderlag.[ID]
		,fakturaunderlag.[FCObjectID]

	--
	-- Uppdatera beräkningarna för fakturaunderlag
	--
	exec [app].[SyncTable]
		@SourceTable = '#FCObject_Fakturaunderlag'
		,@TargetTable = '[insikt].[FCObject_Fakturaunderlag]'
		,@DeleteMode = 3 --Insert/Update
		,@SupressWarnings = 1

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
