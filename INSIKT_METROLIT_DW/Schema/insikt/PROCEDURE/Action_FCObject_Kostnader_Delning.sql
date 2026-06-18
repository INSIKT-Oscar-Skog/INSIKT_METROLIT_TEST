SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE procedure [insikt].[Action_FCObject_Kostnader_Delning] (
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
			,@EventTitle = 'Action_FCObject_Kostnader_Delning'
			,@Description = ''


	declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = 'OK'
		
	-- select * from insikt.FCObject_Kostnader where ID = 70
	-- select * from insikt.FCObject_ÄTA_Kostnader where Property_KostnaderID = 70
	-- TEST
	-- declare 
	-- 	@Elementkey int = 290
	-- 	,@ID int = 70
	-- 	,@UserID int = -1

	-- Hämta alla ÄTAor från källobjektet
	drop table if exists #ÄTAs
	select
		[Property_ÄTAID] = [äk].[Property_ÄTAID]
	into #ÄTAs
	from insikt.FCObject_ÄTA_Kostnader äk
	where 
		FCProjectID = @Elementkey
		and Property_KostnaderID = @ID
		and isnull(äk.IsDeleted, 0) = 0

	-- select * from #ÄTAs
	
	if not exists (select 1 from #ÄTAs)
		begin
			set @EventStatus = -1
			set @EventMessage = 'Ingen ÄTA satt på objektet. Ingen delning genomförd.'
			
		end
	else 
		begin

			drop table if exists #ÄTA_Kostnader
			-- ÄTAor att dela
			select 
				[FCProjectID] = k.FCProjectID
				,[CreatedByUserID] = @UserID
				,[CreatedDate] = getdate()
				,[Property_KostnaderID] = k.ID
				,[Property_ÄTAID] = a.Property_ÄTAID
			into #ÄTA_Kostnader
			from insikt.FCObject_Kostnader k
			cross join #ÄTAs a
			where 
				k.Property_Delning = 1
				and k.FCProjectID = @Elementkey

			union
			-- Existerande ÄTAor
			select 
				[FCProjectID] = k.FCProjectID
				,[CreatedByUserID] = @UserID
				,[CreatedDate] = getdate()
				,[Property_KostnaderID] = k.ID
				,[Property_ÄTAID] = äk.Property_ÄTAID
			from insikt.FCObject_Kostnader k
				inner join insikt.FCObject_ÄTA_Kostnader äk on 
					äk.FCProjectID = k.FCProjectID
					and äk.Property_KostnaderID = k.ID
			where 
				k.Property_Delning = 1

			-- select * from #ÄTA_Kostnader

			-- Lägger in i FCObject_ÄTA_Kostnader så varje kostnad får dem som barn
			exec app.SyncTable
					@SourceTable = '#ÄTA_Kostnader'
					,@TargetTable = 'insikt.FCObject_ÄTA_Kostnader'
					,@JoinColumns = 'FCProjectID, Property_KostnaderID, Property_ÄTAID'
					,@DeleteMode = 1
					,@TargetFilter = 'exists(
						select
							1
						from 
							#ÄTA_Kostnader sync_src
						where sync_src.FCProjectID = insikt.FCObject_ÄTA_Kostnader.FCProjectID
							and sync_src.Property_KostnaderID = insikt.FCObject_ÄTA_Kostnader.Property_KostnaderID
							and sync_src.Property_ÄTAID = insikt.FCObject_ÄTA_Kostnader.Property_ÄTAID
					)'
					,@SupressWarnings = 1

			-- select * from insikt.FCObject_ÄTA_Kostnader

			-- delete from insikt.FCObject_ÄTA_Kostnader where ID = 88

			-- select * from insikt.FCObject_ÄTA_rader where Property_LinkedObjectReferenceID is not null

			-- delete from insikt.FCObject_ÄTA_rader where Property_LinkedObjectReferenceID is not null
				

			drop table if exists #ÄTA_Kostnader_To_Process
			select
				row_number() over (order by Property_KostnaderID desc) as RowNum
				,Property_KostnaderID
			into #ÄTA_Kostnader_To_Process
			from (
				select distinct Property_KostnaderID from #ÄTA_Kostnader
			) a

			-- select * from #ÄTA_Kostnader_To_Process

			declare
				@CurrentKostnaderID int
				,@MaxRowNum int = (select count(*) from #ÄTA_Kostnader_To_Process)
				,@RowNum int = 1

			while @RowNum <= @MaxRowNum
				begin
					select @CurrentKostnaderID = Property_KostnaderID from #ÄTA_Kostnader_To_Process where RowNum = @RowNum

					-- 
					-- Om ÄTA Kostnader har ändrats så uppdatera Kostnader med en kommaseparerad lista av ÄTA:or som är kopplade till Kostnaden 
					--
					exec [dbo].[ETL_FCObject_ÄTA_Kostnader]
						@Type = null
						,@ParamList = null
						,@ParentEventID = @ParentEventID
						,@ObjectReferenceID = @CurrentKostnaderID

					
					--
					-- Skicka över Kostnader till ÄTA-rader
					--
					exec [dbo].[ETL_FCObject_ÄTA_Kostnader_ToRelated]
						@Type = null
						,@ParamList = null
						,@ParentEventID = @ParentEventID
						,@ObjectReferenceID = @CurrentKostnaderID

					set @RowNum = @RowNum + 1
				end

			update insikt.FCObject_Kostnader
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
