SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_Fact_Kundfaktura_NY]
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



DROP table if exists #CustomerInvoiceUniqueCombo

CREATE TABLE #CustomerInvoiceUniqueCombo
(
    BolagID  INT NOT NULL,
    ProjektID  INT NOT NULL,
    KundID  INT  NOT NULL,
    Referensnummer NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_CustomerInvoiceUniqueCombo 
        PRIMARY KEY (Referensnummer)
);

INSERT INTO #CustomerInvoiceUniqueCombo
(
    BolagID,
    ProjektID,
    KundID,
    Referensnummer
)
SELECT 
        gl.[BolagID],
        gl.[ProjektID],
        k.[KundID],
        gl.[Referensnummer]
FROM [dw].[fact_GeneralLedger] gl
    INNER JOIN [dw].[base_Bolag] b 
        ON b.[BolagID] = gl.[BolagID]
    INNER JOIN [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions] ct 
        ON ct.[companyId] = b.[Code]
        AND ct.invoice_invoiceNumber = gl.Referensnummer
    INNER JOIN dw.base_Kund k 
        ON k.Code = ct.invoice_customerId
    INNER JOIN dw.base_FCProject fcp 
        ON fcp.ProjektID = gl.ProjektID;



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
	  ,[Balans]
      ,[Moms]
      ,[Nettosumma]
	  ,[INSIKT_Internt_Fakturanummer]
      ,[AuditUser]
      ,[AuditTime]
      ,[RowTypeID]
				)

	  select 
		[KundID] = isnull(combo.KundID,-12)
		,[ProjektID] = isnull(combo.ProjektID,-3)
		,[KundfakturaID] = isnull(bci.kundfakturaID,-23)
		,[FakturastatusID] =  case
									when ct.amounts_remainingAmount = 0
										then 4  -- Betald
									when ct.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) <= app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_dueDate, 23)))  --Verkar inte finnas i källsystemet sätter temporärt 1 =  2 = stängd
										then 2  -- Öppen
									when ct.amounts_remainingAmount <> 0 and app.GetDateID(GetDate()) > app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_dueDate, 23)))
									    then 3  -- Förfallen
									else -23
							   end		

		,[DateID] = t.DateID
		,[Balans] = ct.amounts_remainingAmount
		,[Moms] = NULL                                                     --????
		,[Nettosumma] = ct.amounts_amount
		,[INSIKT_Internt_Fakturanummer] = ct.invoice_invoiceDescription
		,[AuditUser] = @ProcName
		,[AuditTime] = GETDATE()
		,[RowTypeID] = 228 --kundfakturor

--select * 
	from #CustomerInvoiceUniqueCombo combo
		inner join dw.base_bolag b on b.BolagID = combo.BolagID
		inner join [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions] ct on 
		 ct.invoice_invoiceNumber = combo.Referensnummer
		inner join dw.dim_Time t on
		app.GetDateID(TRY_CONVERT(datetime, LEFT(ct.invoice_valueDate, 23))) = t.[DateID]
		inner join dw.base_Kundfaktura bci on
		 bci.Code = ct.invoice_invoiceNumber
			and bci.KundID = combo.KundID
	
	where combo.[KundID] <> -12

	order by invoice_invoiceNumber asc


	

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
