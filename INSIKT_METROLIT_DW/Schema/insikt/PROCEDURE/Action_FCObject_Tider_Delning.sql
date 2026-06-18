SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE procedure [insikt].[Action_FCObject_Tider_Delning] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@Elementkey int,
		@UserID int
			
	)
	
	as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @ParentEventID int = null
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount


begin try
	--------------------------------------------------------------------------
	-- Start
	--------------------------------------------------------------------------
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'Action_FCObject_Tider_Delning'
			,@Description = ''


	declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = 'OK'
		

	-- TEST
	-- declare 
	-- 	@Elementkey int = 290
	-- 	,@ID int = 17

	-- Hämta alla ÄTAor från källobjektet
	DROP TABLE IF EXISTS #ÄTAs
	SELECT
		[Property_ÄTAID] = [ät].[Property_ÄTAID]
	INTO #ÄTAs
	FROM insikt.FCObject_ÄTA_Tider ät
	WHERE 
		FCProjectID = @Elementkey
		AND Property_TiderID = @ID
		and isnull(ät.IsDeleted, 0) = 0

	-- select * from #ÄTAs
	
	if not exists (select 1 from #ÄTAs)
		begin
			set @EventStatus = -1
			set @EventMessage = 'Ingen ÄTA satt på objektet. Ingen delning genomförd.'
			
		end
	else 
		begin

			drop table if exists #ÄTA_Tider
			-- ÄTAor att dela
			select 
				[FCProjectID] = t.FCProjectID
				,[CreatedByUserID] = @UserID
				,[CreatedDate] = getdate()
				,[Property_TiderID] = t.ID
				,[Property_ÄTAID] = a.Property_ÄTAID
			into #ÄTA_Tider
			from insikt.FCObject_Tider t
			cross join #ÄTAs a
			where 
				t.Property_Delning = 1
				and t.FCProjectID = @Elementkey

			union
			-- Existerande ÄTAor
			select 
				[FCProjectID] = t.FCProjectID
				,[CreatedByUserID] = @UserID
				,[CreatedDate] = getdate()
				,[Property_TiderID] = t.ID
				,[Property_ÄTAID] = ät.Property_ÄTAID
			from insikt.FCObject_Tider t
				inner join insikt.FCObject_ÄTA_Tider ät on 
					ät.FCProjectID = t.FCProjectID
					and ät.Property_TiderID = t.ID
			where 
				t.Property_Delning = 1

			exec app.SyncTable
					@SourceTable = '#ÄTA_Tider'
					,@TargetTable = 'insikt.FCObject_ÄTA_Tider'
					,@JoinColumns = 'FCProjectID, Property_TiderID, Property_ÄTAID'
					,@DeleteMode = 1
					,@TargetFilter = 'exists(
						select
							1
						from 
							#ÄTA_Tider sync_src
						where sync_src.FCProjectID = insikt.FCObject_ÄTA_Tider.FCProjectID
							and sync_src.Property_TiderID = insikt.FCObject_ÄTA_Tider.Property_TiderID
							and sync_src.Property_ÄTAID = insikt.FCObject_ÄTA_Tider.Property_ÄTAID
					)'
					,@SupressWarnings = 1

			-- select * from insikt.FCObject_ÄTA_Tider

			drop table if exists #ÄTA_Tider_To_Process
			select
				row_number() over (order by Property_TiderID desc) as RowNum
				,Property_TiderID
			into #ÄTA_Tider_To_Process
			from (
				select distinct Property_TiderID from #ÄTA_Tider
			) a

						declare
				@CurrentTiderID int
				,@MaxRowNum int = (select count(*) from #ÄTA_Tider_To_Process)
				,@RowNum int = 1

			while @RowNum <= @MaxRowNum
				begin
					select @CurrentTiderID = Property_TiderID from #ÄTA_Tider_To_Process where RowNum = @RowNum

					exec [insikt].[FCObject_EventValidation_ÄTA Tider]
						@EventName = 'FCObject_Inserted'
						,@ID = @ID
						,@FCObjectID = @FCObjectID
						,@FCVersionID = NULL
						,@ElementKey = @Elementkey
						,@UserID = @UserID
						,@ÄTAID = NULL
						,@ParentEventID = null
						,@TiderID = @CurrentTiderID

					set @RowNum = @RowNum + 1
				end

			update insikt.FCObject_Tider
			set Property_Delning = 0
			where FCProjectID = @Elementkey
				and Property_Delning = 1







		end
	

	select
        Status = @EventStatus
        ,Message = @EventMessage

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
