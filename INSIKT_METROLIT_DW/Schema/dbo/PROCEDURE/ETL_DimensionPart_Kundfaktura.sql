SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_DimensionPart_Kundfaktura]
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
			,@EventTitle = 'ETL Dimension Part: Kundfaktura'
			,@Description = null


	-- Deduplicera, behåll senaste per faktura och bolag
	drop table if exists #CustomerTransactions
	select *
	into #CustomerTransactions
	from (
		select *,
			ROW_NUMBER() over (
				partition by [companyId], [invoice_invoiceNumber]
				order by [transactionDate] desc
			) as rn
		from [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions]
	) x
	where rn = 1

	SELECT distinct
	KundID = isnull(k.KundID,-12)
	,Code = ct.invoice_invoiceNumber
	,Name =isnull(k.Name ,ct.invoice_invoiceNumber)
	,DisplayName =  cast(ct.invoice_invoiceNumber as varchar(80)) + isnull(' ' + k.Name, '')
	,[Förfallodatum] = app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_dueDate, 23)))
	,Fakturadatum = app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_valueDate, 23)))
	,FakturastatusID = case
								when ct.amounts_remainingAmount = 0
									then 4  -- Betald
								when ct.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) <= app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_dueDate, 23)))  --Verkar inte finnas i källsystemet sätter temporärt 1 =  2 = stängd
									then 2  -- Öppen
								when ct.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) > app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_dueDate, 23)))
									then 3  -- Förfallen
								else -23
							end	
		
	into #Kundfakturor
	-- drop table #Kundfakturor
	--select * 
	from #CustomerTransactions ct  -- Bytt från [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions]
		left join dw.base_Kund k on
			k.Code = ct.invoice_customerId 
	where ct.companyId = '34'
 
	exec [app].[SyncDimensionPart]
		@DimensionPartTypeID = 23
		,@InputTable = '#Kundfakturor'
		,@ChangesBy = @ProcName	
		,@ParentEventID = @EventIDStack		
			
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
