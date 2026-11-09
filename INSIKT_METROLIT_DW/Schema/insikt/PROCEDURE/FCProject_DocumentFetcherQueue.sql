SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [insikt].[FCProject_DocumentFetcherQueue]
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
			,@EventTitle = 'FCProject_DocumentFetcherQueue'
			,@Description = ''

		drop table if exists #documentArchive
		select
			docGuid   = docGuid
			,CompanyId = index1
			,Voucher_no = index2
			,revision = revision
		into #documentArchive
		-- select distinct documentType
		from
		 [INSIKT_METROLIT_SA].unit4.DocumentArchive
		where
			documentType in ('SO13_PDF','PR-ORINV')
			and index1 = '34'
		
	
		
		drop table if exists #extractDocGuid
		select distinct 
			docGuid = doc.docGuid
			,CompanyId = doc.CompanyId
			,Voucher_no = doc.Voucher_no
			,Revision = doc.revision
		into #extractDocGuid
		-- select * 
		from
			#documentArchive doc
			inner join dw.fact_GeneralLedger f on
				doc.Voucher_no = f.VOUCHER_NO
		where
			f.ProjektID <> -3



		drop table if exists #DocumentFetcherQueue_Sync
		select
			docGuid
			,CompanyId 
			,Revision
		into #DocumentFetcherQueue_Sync
		from
			#extractDocGuid doc
			where
				not exists ( select 1
							from [INSIKT_METROLIT_SA].unit4_api.DocumentFetcherQueue dque
							where dque.docGuid = doc.docGuid
							and dque.revision = doc.revision
							)	


	exec app.SyncTable
			@SourceTable = '#DocumentFetcherQueue_Sync'
			,@TargetTable = 'INSIKT_METROLIT_SA.unit4_api.DocumentFetcherQueue'
			,@JoinColumns = 'docGuid, CompanyId'
			,@DeleteMode = 3


		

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
