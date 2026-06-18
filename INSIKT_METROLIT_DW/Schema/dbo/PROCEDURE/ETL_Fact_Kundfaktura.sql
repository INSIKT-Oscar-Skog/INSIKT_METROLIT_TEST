SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_Fact_Kundfaktura]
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
			,@EventTitle = 'ETL Fact Kundfaktura'
			,@Description = ''


--Hämta endast en rad med fakturanummer, hämtar senaste baserat på transactiondate
drop table if exists #CustomerTransactions
select *
into #CustomerTransactions
from (
    select *,
        ROW_NUMBER() over (
            partition by [companyId], [invoice_invoiceNumber]
            order by [transactiondate] desc
        ) as rn
    from [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions]
) x
where rn = 1

drop table if exists #CustomerInvoiceUniqueCombo
select
    [BolagID] = gl.[BolagID]
    ,[ProjektID] = gl.[ProjektID]
    ,[KundID] = k.[KundID]
    ,[Referensnummer] = gl.[Referensnummer]
    ,GLAmount = SUM(gl.Amount)
    ,amounts_remainingAmount = ct.amounts_remainingAmount
    ,KundfakturaID = bci.KundfakturaID
    ,invoice_dueDate = ct.invoice_dueDate
    ,invoice_orderNumber = ct.invoice_orderNumber
    ,invoice_invoiceNumber = ct.invoice_invoiceNumber
    ,invoice_valueDate = ct.invoice_valueDate
	,KontoID = gl.KontoID
into #CustomerInvoiceUniqueCombo
from [dw].[fact_GeneralLedger] gl
    inner join [dw].[base_Bolag] b on 
        b.[BolagID] = gl.[BolagID]
    inner join #CustomerTransactions ct on 
        ct.[companyId] = b.[Code]
        and ct.invoice_invoiceNumber = gl.Referensnummer
    inner join dw.base_Kund k on
        k.Code = ct.invoice_customerId
    inner join dw.base_Kundfaktura bci on
        bci.Code = ct.invoice_invoiceNumber
        and bci.KundID = k.KundID
where gl.ProjektID <> -3       --La till denna för att ej få med de som inte är kopplade till ett projekt
group by
    gl.[BolagID]
    ,gl.[ProjektID]
    ,k.[KundID]
    ,gl.[Referensnummer]
    ,ct.amounts_remainingAmount
    ,bci.KundfakturaID
    ,ct.invoice_dueDate
    ,ct.invoice_orderNumber
    ,ct.invoice_invoiceNumber
    ,ct.invoice_valueDate
	,gl.KontoID


	drop table if exists #final
	select cio.*
	into #final
	from #CustomerInvoiceUniqueCombo cio
	inner join dw.base_Konto k on
		cio.KontoID = k.KontoID
	where K.code > '2999'  -- Vill bara få det fakturerade beloppet, 877 = "projekt fakturering"


	select * from #final

	-- Fullständig omladdning av tabellen
	--select * from #CustomerInvoiceUniqueCombo

	--drop table #CustomerInvoiceUniqueCombo


	
	truncate table dw.fact_Kundfaktura

	insert into dw.fact_Kundfaktura(
     
      [KundID]
      ,[ProjektID]
	  ,[KundfakturaID]
	  ,[FakturastatusID]
      ,[DateID]
      ,[Nettosumma]
	  ,[Fakturanummer]
	  ,[Löpnummer]
      ,[AuditUser]
      ,[AuditTime]
      ,[RowTypeID]
				)

	  select 
		[KundID] = isnull(combo.KundID,-12)
		,[ProjektID] = isnull(combo.ProjektID,-3)
		,[KundfakturaID] = isnull(combo.kundfakturaID,-23)
		,[FakturastatusID] =  case
									when combo.amounts_remainingAmount = 0
										then 4  -- Betald
									when combo.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) <= app.GetDateID(TRY_CONVERT(datetime, LEFT(combo.invoice_dueDate, 23)))  --Verkar inte finnas i källsystemet sätter temporärt 1 =  2 = stängd
										then 2  -- Öppen
									when combo.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) > app.GetDateID(TRY_CONVERT(datetime, LEFT(combo.invoice_dueDate, 23)))
									    then 3  -- Förfallen
									else -23
							   end		

		,[DateID] = t.DateID
		,[Nettosumma] = combo.GLAmount
		,[Fakturanummer] = combo.invoice_invoiceNumber
		,[Löpnummer] = combo.invoice_orderNumber
		,[AuditUser] = @ProcName
		,[AuditTime] = GETDATE()
		,[RowTypeID] = 228 --kundfakturor

--select * 
	from #final combo
    inner join dw.dim_Time t on app.GetDateID(TRY_CONVERT(datetime, LEFT(combo.invoice_valueDate, 23))) = t.[DateID]
	where combo.KundID <> -12
	order by combo.invoice_invoiceNumber asc 
	
		--#CustomerInvoiceUniqueCombo combo --#CustomerInvoiceUniqueCombo combo. ny logik kring verifkationstyp och att vi går mot GL istället.
		--inner join dw.base_bolag b on b.BolagID = combo.BolagID
		--inner join [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions] ct on 
		--	ct.[companyId] = b.[Code]
		--	and ct.invoice_invoiceNumber = combo.Referensnummer
		--inner join dw.dim_Time t on app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_valueDate, 23))) = t.[DateID]
		--inner join dw.base_Kundfaktura bci on
		-- bci.Code = ct.invoice_invoiceNumber
		--	and bci.KundID = combo.KundID
	
	--where combo.[KundID] <> -12

	--order by invoice_invoiceNumber asc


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
