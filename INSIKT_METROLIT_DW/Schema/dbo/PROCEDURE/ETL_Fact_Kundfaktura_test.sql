SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_Fact_Kundfaktura_test]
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
			,@EventTitle = 'ETL Fact Kundfaktura test'
			,@Description = ''



	
	truncate table dw.fact_Kundfaktura_test

	insert into dw.fact_Kundfaktura_test(
     
      [KundID]
      ,[ProjektID]
	  ,[KundfakturaID]
	  ,[FakturastatusID]
      --,[DateID]
	  ,[Belopp]
       ,[Fakturanummer]
	  --,[Löpnummer]
      ,[AuditUser]
     ,[AuditTime]
      --,[RowTypeID]
				)

	  select 
		[KundID] = isnull(kund.KundID,-12)
		,[ProjektID] = isnull(p.ProjektID,-3)
		,[KundfakturaID] = isnull(k.kundfakturaID,-23)
		,[FakturastatusID] =
			CASE
				WHEN f.amounts_remainingAmount = 0
					THEN 4 -- Betald

				WHEN f.amounts_remainingAmount <> 0
					 AND CAST(GETDATE() AS date) <=
						 TRY_CONVERT(date, CONVERT(varchar(8), k.Förfallodatum), 112)
					THEN 2 -- Öppen

				WHEN f.amounts_remainingAmount <> 0
					 AND CAST(GETDATE() AS date) >
						 TRY_CONVERT(date, CONVERT(varchar(8), k.Förfallodatum), 112)
					THEN 3 -- Förfallen

				ELSE -23
			END
	--	,[DateID] = t.DateID
		,[Belopp] = f.amounts_remainingAmount
		,[Fakturanummer] = f.invoice_invoiceNumber
		--,[Löpnummer] = combo.invoice_orderNumber
		,[AuditUser] = @ProcName
		,[AuditTime] = GETDATE()
		--,[RowTypeID] = 228 --kundfakturor

--select * 
	from insikt_metrolit_sa.[unit4].[Projektreskontra] f
	inner join dw.base_Kundfaktura k on
		k.Code = f.invoice_invoiceNumber
	inner join dw.base_Kund kund on
		kund.code = f.invoice_customerId
	inner join dw.base_Projekt p on
		p.Code = f.projectId
	order by Fakturadatum desc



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
