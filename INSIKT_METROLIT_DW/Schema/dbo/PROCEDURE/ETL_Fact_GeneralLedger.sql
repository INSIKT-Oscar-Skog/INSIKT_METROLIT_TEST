SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [dbo].[ETL_Fact_GeneralLedger]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ForeReloadFromUpdatedAt datetime = null
	,@ForceFullReloadFromSA bit = 0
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
			,@EventTitle = 'ETL Fact: ETL_Fact_GeneralLedger'
			,@Description = ''

	----------------------------------------------------------------------------
	---- Ladda faktatabell för huvudbok
	----------------------------------------------------------------------------		
	
	
	if isnull(@ForceFullReloadFromSA, 0) = 0
		begin
			--
			-- Inkrementell laddning av faktatabell
			--
			
			-- Hämta timestamp för senaste ändringarna som laddats till vår faktatabell		

			declare @GetChangesFrom datetime2
			if @ForeReloadFromUpdatedAt is null
				select
					@GetChangesFrom = isnull(dateadd(SECOND, -1000, max(Unit4LastUpdatedAt)), '1900-01-01')
				from
					[dw].[fact_GeneralLedger_Unit4_UpdatedAt]
			else
				set @GetChangesFrom = @ForeReloadFromUpdatedAt


			
			SELECT
				[PostingDateID] =
					case when f.Period % 100 = 0 -- Är perioden 00?
							then (f.Period / 100) * 10000 + 101  -- Lägg all ingående balans på fösta januari för balansåret
						when f.Period % 100 = 13 -- Är perioden 13?
							then (f.Period / 100) * 10000 + 1201 --Lägg in all på den första december. 
						when f.period= t.MonthID
							then t.DateID 
						when f.period < t.MonthID
							then  [app].[EoMonth] (f.Period * 100 + 1) 
					else f.Period * 100 + 1
					end 

				,[GLTransactionTypeID] = 1 --Normaltransaktion
				,[KontoID] = isnull([Konto].[KontoID], -1)
				,[BolagID] = isnull([Bolag].[BolagID], -15)
				,[AffärsområdeID] = isnull([Affärsområde].[AffärsområdeID], -24)
				,[ProjektID] = isnull([Projekt].[ProjektID], -3)
				,[LeverantörID] = coalesce(Leverantör.LeverantörID, leverantörCODE.LeverantörID, -11) 
				,[MotPartID] = isnull([Motpart].[MotpartID], -25)
				,[VerifikationstypID] = isnull([Verifikationstyp].[VerifikationstypID], -26)
				--,[UnderprojektID] = isnull([Projekt].[ProjektID], -3)
				,[Amount] = Amounts_Amount--iif(f.IsDeleted = 1, 0.0, (isnull(f.DEBET_AMOUNT,0)-isnull(f.CREDIT_AMOUNT,0)))
				,[Number] = NULL--Verkar inte finnas något antal     iif(f.IsDeleted = 1, 0.0, f.QUANTITY)
			--	RowtypeID
			--		Får i normalfallet 3 olika värden vid laddning av huvudbok.
			--	  1:	Normal huvudbokstransaktion (resultat och balansbokningar)
			--	  10:	Ingående balans för räkenskapsåret. PostingDateID ska sättas till den första datumet i räkenskapsåret.
			--			Ingående blanser finns inte alltid i källsystemet och då kommer de automatiskt att räknas ut av ETL_Fact_GeneralLedger_BalanceCalc
			--			som anropas automatiskt.
			--	  11:	I DW:t genererade ingående balanser för räkenskapsåret. I de fall inga ingående balanser laddats från källsystemet så kommer
			--			proceduren ETL_Fact_GeneralLedger_BalanceCalc (som anropas by default) att räkna ut dessa automatiskt och ge dessa beräknade 
			--			saldo-rader RowTypeID = 11. RowType=11 ska alltså aldrig sättas i den här proceduren.
			--
				,[RowTypeID] = 
					iif
					(
						f.Period % 100 = 0 -- Är perioden 00?
						,10 -- Årets ingående balans
						,1 --Normal huvudbokstransaktion	
					)
					
				,[SA_SourceSystemID] = 1
				--,[VerifikationstypID] = isnull([Verifikationstyp].[VerifikationstypID], -8)
				,VOUCHER_NO =f.TransactionNumber 
				,ROW_NO = f.AdditionalInformation_SequenceNumber
			--	,[GLTransactionTypeID] = 
			--		case 
			--			when f.IsBokslutsdisposition = 1 then 2 -- Bokslutsdisposition
			--		else 1 -- Normaltransaction
			--	end
				,Vertext = case 
								when ltrim(rtrim(f.Invoice_InvoiceDescription)) = '' 
									then f.Invoice_ExternalReference
								else f.Invoice_InvoiceDescription 
								end
				,Referensnummer = f.Invoice_InvoiceNumber
				,SourceRowVersion = f.lastUpdated_updatedAt
				,Löpnummer = f.additionalinformation_ordernumber
				,AVV1 = f.categories_dim6
				,TransaktionsDatumID = app.GetDateID(f.TransactionDate)
			into #NewAndChangedGLRows
			--select top(10) * 
			from
			 [INSIKT_METROLIT_SA].[unit4].[GeneralLedgerTransactions] f
		
	
					left join [dw].[dim_Time] t on
					t.date = f.TransactionDate		
					
					left join [dw].[base_Konto] [Konto] on
						[Konto].Code = f.AccountingInformation_Account
					
					left join [dw].[base_Bolag] [Bolag] on
						[Bolag].Code = f.companyId
				
					left join [dw].[base_Projekt] [Projekt] on
						[Projekt].Code = f.categories_dim4-- underprojekt 

					left join [dw].[base_Affärsområde] [Affärsområde] on
						[Affärsområde].Code = projekt.affärsområdeCode -- affärsområde

					left join [dw].[base_Leverantör] [Leverantör] on
						[Leverantör].Code = f.Invoice_CustomerOrSupplierId
					
					left join [dw].[base_Leverantör] [LeverantörCODE] on
						[LeverantörCODE].Code = f.Invoice_CustomerOrSupplierId

					left join [dw].[base_Motpart] [Motpart] on
						[Motpart].Code = f.categories_dim7 -- Motpart
					
					left join [dw].[base_Verifikationstyp] [Verifikationstyp] on
						[Verifikationstyp].code = f.transactionType -- transaktionstyp

			where
				 f.lastUpdated_updatedAt >= @GetChangesFrom 
				 and f.period not in (202200,202300,202400) -- de vill inte ha med någon gamal balans då den är felaktig. 
				 and f.companyId = '34'

		


			if @TranCount = 0 begin tran
			
			exec app.SyncTable
				@SourceTable = '#NewAndChangedGLRows'
				,@TargetTable = '[dw].[fact_GeneralLedger]'
				,@JoinColumns =  'VOUCHER_NO, ROW_NO'
				,@DeleteMode = 3
				

			insert into [dw].[fact_GeneralLedger_Unit4_UpdatedAt]
			(
				[Unit4LastUpdatedAt]
			)
			select
				max(SourceRowVersion)
			from
				#NewAndChangedGLRows

			if @TranCount = 0 commit tran
			

			drop table #NewAndChangedGLRows			
		end	
	else
		begin
			--
			-- Kör en full omladdning
			--
			SELECT
				[PostingDateID] =
					case when f.Period % 100 = 0 -- Är perioden 00?
							then (f.Period / 100) * 10000 + 101  -- Lägg all ingående balans på fösta januari för balansåret
						when f.Period % 100 = 13 -- Är perioden 13?
							then (f.Period / 100) * 10000 + 1201 --Lägg in all på den första december. 
						when f.period= t.MonthID
							then t.DateID 
						when f.period < t.MonthID
							then  [app].[EoMonth] (f.Period * 100 + 1) 
					else f.Period * 100 + 1
					end 

				,[GLTransactionTypeID] = 1 --Normaltransaktion
				,[KontoID] = isnull([Konto].[KontoID], -1)
				,[BolagID] = isnull([Bolag].[BolagID], -15)
				,[AffärsområdeID] = isnull([Affärsområde].[AffärsområdeID], -24)
				,[ProjektID] = isnull([Projekt].[ProjektID], -3)
				,[LeverantörID] = coalesce(Leverantör.LeverantörID, leverantörCODE.LeverantörID, -11) 
				,[MotPartID] = isnull([Motpart].[MotpartID], -25)
				,[VerifikationstypID] = isnull([Verifikationstyp].[VerifikationstypID], -26)
				--,[UnderprojektID] = isnull([Projekt].[ProjektID], -3)
				,[Amount] = Amounts_Amount--iif(f.IsDeleted = 1, 0.0, (isnull(f.DEBET_AMOUNT,0)-isnull(f.CREDIT_AMOUNT,0)))
				,[Number] = NULL--Verkar inte finnas något antal     iif(f.IsDeleted = 1, 0.0, f.QUANTITY)
			--	RowtypeID
			--		Får i normalfallet 3 olika värden vid laddning av huvudbok.
			--	  1:	Normal huvudbokstransaktion (resultat och balansbokningar)
			--	  10:	Ingående balans för räkenskapsåret. PostingDateID ska sättas till den första datumet i räkenskapsåret.
			--			Ingående blanser finns inte alltid i källsystemet och då kommer de automatiskt att räknas ut av ETL_Fact_GeneralLedger_BalanceCalc
			--			som anropas automatiskt.
			--	  11:	I DW:t genererade ingående balanser för räkenskapsåret. I de fall inga ingående balanser laddats från källsystemet så kommer
			--			proceduren ETL_Fact_GeneralLedger_BalanceCalc (som anropas by default) att räkna ut dessa automatiskt och ge dessa beräknade 
			--			saldo-rader RowTypeID = 11. RowType=11 ska alltså aldrig sättas i den här proceduren.
			--
				,[RowTypeID] = 
					iif
					(
						f.Period % 100 = 0 -- Är perioden 00?
						,10 -- Årets ingående balans
						,1 --Normal huvudbokstransaktion	
					)
					
				,[SA_SourceSystemID] = 1
				--,[VerifikationstypID] = isnull([Verifikationstyp].[VerifikationstypID], -8)
				,VOUCHER_NO =f.TransactionNumber 
				,ROW_NO = f.AdditionalInformation_SequenceNumber
			--	,[GLTransactionTypeID] = 
			--		case 
			--			when f.IsBokslutsdisposition = 1 then 2 -- Bokslutsdisposition
			--		else 1 -- Normaltransaction
			--	end
				,Vertext = case 
								when ltrim(rtrim(f.Invoice_InvoiceDescription)) = '' 
									then f.Invoice_ExternalReference
								else f.Invoice_InvoiceDescription 
								end
				,Referensnummer = f.Invoice_InvoiceNumber
				,SourceRowVersion = f.lastUpdated_updatedAt
				,Löpnummer = f.additionalinformation_ordernumber
				,AVV1 = f.categories_dim6
				,TransaktionsDatumID = app.GetDateID(f.TransactionDate)
			into #full
			--select top(10) * 
			from
			 [INSIKT_METROLIT_SA].[unit4].[GeneralLedgerTransactions] f
		
	
					left join [dw].[dim_Time] t on
					t.date = f.TransactionDate		
					
					left join [dw].[base_Konto] [Konto] on
						[Konto].Code = f.AccountingInformation_Account
					
					left join [dw].[base_Bolag] [Bolag] on
						[Bolag].Code = f.companyId
				
					left join [dw].[base_Projekt] [Projekt] on
						[Projekt].Code = f.categories_dim4-- underprojekt 

					left join [dw].[base_Affärsområde] [Affärsområde] on
						[Affärsområde].Code = projekt.affärsområdeCode -- affärsområde

					left join [dw].[base_Leverantör] [Leverantör] on
						[Leverantör].Code = f.Invoice_CustomerOrSupplierId
					
					left join [dw].[base_Leverantör] [LeverantörCODE] on
						[LeverantörCODE].Code = f.Invoice_CustomerOrSupplierId

					left join [dw].[base_Motpart] [Motpart] on
						[Motpart].Code = f.categories_dim7 -- Motpart
					
					left join [dw].[base_Verifikationstyp] [Verifikationstyp] on
						[Verifikationstyp].code = f.transactionType -- transaktionstyp

			where
				 f.period not in (202200,202300,202400) -- de vill inte ha med någon gamal balans då den är felaktig. 
				 and f.companyId = '34'



			if @TranCount = 0 begin tran
			
			exec app.SyncTable
				@SourceTable = '#full'
				,@TargetTable = '[dw].[fact_GeneralLedger]'
				,@JoinColumns =  'VOUCHER_NO, ROW_NO'
				,@DeleteMode = 3



			if @TranCount = 0 commit tran

		end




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
