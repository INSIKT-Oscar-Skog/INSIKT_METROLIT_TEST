SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [dbo].[ETL_DimensionPart_Leverantörfaktura]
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
			,@EventTitle = 'ETL Dimension Part: Leverantörfaktura'
			,@Description = null

		

		--Filtrera bort dubletter i fakturanummer
		drop table if exists #SupplierTransactions
		select *
		into #SupplierTransactions
		from (
			select *,
				ROW_NUMBER() over (
					partition by [CompanyId], [invoice_invoiceNumber], [invoice_supplierId]
					order by [transactionDate] desc
				) as rn
			from [INSIKT_METROLIT_SA].[unit4].[SupplierTransactions]
		) x
		where rn = 1

		SELECT 
		BolagID = b.BolagID
		,LeverantörID = isnull(l.LeverantörID,-11)
		,Code = concat_ws(':',st.invoice_invoiceNumber,st.invoice_supplierid)
		,Name = isnull(l.Name ,st.invoice_invoiceNumber)
		,DisplayName =  cast(st.invoice_invoiceNumber as varchar(80)) + isnull(' ' + l.Name, '')
		,Förfallodatum =  app.GetDateID(TRY_CONVERT(datetime, LEFT(st.invoice_dueDate, 23)))
		,Fakturadatum = app.GetDateID(TRY_CONVERT(datetime, LEFT(st.invoice_invoiceDate, 23)))
		,FakturastatusID =   case
									when st.amounts_remainingAmount = 0
										then 4  -- Betald
									when st.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) <= app.GetDateID(TRY_CONVERT(datetime, LEFT(st.invoice_dueDate, 23)))  --Verkar inte finnas i källsystemet sätter temporärt 1 =  2 = stängd
										then 2  -- Öppen
									when st.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) > app.GetDateID(TRY_CONVERT(datetime, LEFT(st.invoice_dueDate, 23)))
									    then 3  -- Förfallen
									else -23
							  end   
	into #Leverantörsfaktura -- drop table #Leverantörsfaktura
	--select * 
	from #SupplierTransactions st  -- Bytt från [INSIKT_METROLIT_SA].[unit4].[SupplierTransactions]
		left join dw.base_Leverantör l on
			l.Code = st.invoice_supplierId 
		left join [dw].[base_Bolag] b on
			b.Code = st.CompanyId
	where st.companyId = '34'
		and app.GetDateID(TRY_CONVERT(datetime, LEFT(st.invoice_dueDate, 23))) > 19000101

	 
	exec [app].[SyncDimensionPart]
		@DimensionPartTypeID = 18
		,@InputTable = '#Leverantörsfaktura'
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
