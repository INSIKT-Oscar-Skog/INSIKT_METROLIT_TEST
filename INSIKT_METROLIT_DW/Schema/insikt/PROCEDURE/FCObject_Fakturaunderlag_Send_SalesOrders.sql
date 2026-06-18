SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE proc [insikt].[FCObject_Fakturaunderlag_Send_SalesOrders]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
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
			,@EventTitle = 'FCProject_Fakturaunderlag_Send_SalesOrder'
			,@Description = '' 

		--declare @FCProjectID int = 310
		
	

		--select * from INSIKT_METROLIT_SA.unit4.Send_SalesOrders

		

		--declare @ObjectReferenceID int = 87
		
		drop table if exists #fakturaunderlag
		
		select
			fakturaunderlagID = fkUnderlag.ID -- ändrat från property_nr till ID. 
			,FCProjectID	  = fkUnderlag.FCProjectID
			,ProjectCode      = fcp.Code
			,FakturaunderlagFCObjectID = fkUnderlag.FCObjectID
			,SA_SendSourceId = fkUnderlag.Property_Internt_fakturanummer
			,Artikel = fkUnderlag.Property_Artikelnummer
			,Motpart = fkUnderlag.Property_Motpart
			,Märkning = fkUnderlag.Property_Märkning
			,Kundtyp = fkUnderlag.Property_Kundtyp
			,Betalningsvillkor = fkUnderlag.Property_FakturaunderlagbetalningsvilkorID
		into
			#fakturaunderlag
			-- select * 
		from
			insikt.FCObject_Fakturaunderlag fkUnderlag
			inner join dw.base_FCProject fcp on
					fcp.FCProjectID = fkUnderlag.FCProjectID
			--left join INSIKT_METROLIT_SA.unit4.Send_SalesOrders salesOrders on
			--		salesOrders.SA_SendSourceId = fkUnderlag.Property_Internt_fakturanummer
		where 
				(fkUnderlag.Property_Skicka = 1
				--and salesOrders.SA_SendSourceId is null
				and fkUnderlag.ID = @ObjectReferenceID)
				--and @ObjectReferenceID is null)
				--or
				--	fkUnderlag.ID = @ObjectReferenceID -- bara för att kunna ladda om ett specifikt underlag.
		
		
		-- Det här är för salesorder enligt JSON försäljningsorder excel filen.

		drop table if exists #Send_SalesOrders
		select 
		           [SA_SendSourceId] = fk.SA_SendSourceId-- Den ska med (vår interna)
		           ,[SA_SendStatusId] = -1 -- den ska med  (vår interna. Sätter -1 som vi har gjort i send_forcecast)
		           ,[companyId] = '34' -- den ska med TM i test, 34 i prod.
		           ,[externalReference] = fk.Märkning--fkUnderlag.Property_Er_referens -- Det här är märkning i unit4
				   ,[externalOrderId] = fk.SA_SendSourceId -- vi skickar med internt fakturanummer som vi sedan kan fånga upp i customerTransactions.
		           ,[orderDate] = fkUnderlag.CreatedDate --- den ska med. Men vad är order date i insikt då? Tar nu created date
		           ,[orderType] = 22 -- den ska med. Sätter = 22 enligt exempel. Hur ska detta sättas senare? saknar vi fält i insikt?
		           ,[customerId] = kund.Code  
		           ,[accountable] = fkUnderlag.Property_Er_referens -- det här är er ref i unit4.
		           ,[responsible] = ast.[Name] -- Bjanca ville att vi ska skicka hela namnet och inte code.
		           ,[salesPerson]  = null --fkUnderlag.Property_Vår_referens -- heter salesman i JSON formatet. Detta saknas i fakturaunderlaget? kör samma som responsible just nu.
		           ,[transactionType] = 11 -- den ska med men saknas i SA tabellen. SKA ALLTID VARA 11.
				   ,[period] = app.MonthID(app.GetDateID(fkUnderlag.CreatedDate)) -- den ska med men saknas i SA tabellen och vad är perioden i insikt. En specialare nu.
				   ,[status] = 'N' -- den ska med men saknas i SA tabellen. Kan det finnas fler statusar?
				   ,[treatmentCode] = 22 -- den ska med men saknas i SA tabellen. SKA ALLTID VARA 22.
		           ,[invoicing_invoiceRecipientId] = kund.Code -- den ska med
		           ,[invoicing_headerText]  = null  -- valfri
		           ,[invoicing_footerText]  = fkUnderlag.Property_Beskrivning  -- valfri
		           ,[invoicing_paymentMethod] = 'IP'  -- den ska med och ska alltid vara IP.
				   ,[invoicing_paymentTerms] = betalningsvilkor.Code
				   ,[invoicing_text2] = fk.ProjectCode
		into #Send_SalesOrders
		-- select * 
		from
			insikt.FCObject_Fakturaunderlag fkUnderlag
			inner join #fakturaunderlag fk on
					fk.FakturaunderlagFCObjectID = fkUnderlag.FCObjectID
			inner join dw.base_Kund kund on
					kund.KundID = fkUnderlag.Property_KundID
			inner join dw.base_Fakturaunderlagbetalningsvilkor fvilkor on
					fvilkor.FakturaunderlagbetalningsvilkorID = fkUnderlag.Property_FakturaunderlagbetalningsvilkorID
			inner join dw.base_Anställd ast on
					ast.AnställdID = fkUnderlag.Property_Vår_referens
			inner join dw.base_Fakturaunderlagbetalningsvilkor betalningsvilkor on
					betalningsvilkor.FakturaunderlagbetalningsvilkorID = fk.Betalningsvillkor
			
		

		
		-- Sync här till Send_SalesOrder
		
		exec app.SyncTable
					@SourceTable = '#Send_SalesOrders'
					,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders]'
					,@JoinColumns = 'SA_SendSourceId'
					,@DeleteMode = 3
		

		


		-- sales_orders_orderlines
		
		drop table if exists #Send_SalesOrders_Orderlines_Fact



		-- Vi måste hantera vardera underlag olika. Vi skapar en temp tabell men olika inserts.

		

		create table #Send_SalesORders_OrderLines_Fact
													(
														SA_SendSourceID nvarchar(20),
														orderNumber int,
														Amount int,
														currencyAmount int,
														currencyCode nvarchar(20),
														lineNumber int,
														lineStatus CHAR(1),
														percentageSplit INT,
														productDescription nvarchar(max),
														productCode nvarchar(20),
														quantity int,
														sequenceNumber int NULL,
														taxAmount int NULL,
														taxCode nvarchar(20),
														unit nvarchar(20),
														unitPrice int NULL,
														unitPriceC int NULL,
														GL_Analysis_orderLineNumber int,
														GL_Analysis_orderNumber int,
														GL_Analysis_lineNumber int,
														GL_Analysis_accounting_dim4_attributeId nvarchar(50),
														GL_Analysis_accounting_dim4_dimValue nvarchar(50),
														GL_Analysis_accounting_dim7_attributeId nvarchar(50),
														GL_Analysis_accounting_dim7_dimValue nvarchar(50),
														CONSTRAINT PK_Send_SalesORders_OrderLines_Fact 
																PRIMARY KEY (SA_SendSourceID, lineNumber, orderNumber,GL_Analysis_orderLineNumber)
													   
													  );

		insert into #Send_SalesORders_OrderLines_Fact
													(
													    SA_SendSourceID,
													    orderNumber,
													    Amount,
													    currencyAmount,
													    currencyCode,
													    lineNumber,
													    lineStatus,
													    percentageSplit,
													    productDescription,
													    productCode,
													    quantity,
													    sequenceNumber,
													    taxAmount,
													    taxCode,
													    unit,
													    unitPrice,
													    unitPriceC,
													    GL_Analysis_orderLineNumber,
													    GL_Analysis_orderNumber,
													    GL_Analysis_lineNumber,
													    GL_Analysis_accounting_dim4_attributeId,
													    GL_Analysis_accounting_dim4_dimValue,
														GL_Analysis_accounting_dim7_attributeId,
														GL_Analysis_accounting_dim7_dimValue 
													)
		select
				 SA_SendSourceID = fk.SA_SendSourceId
				,orderNumber = fk.fakturaunderlagID
				,Amount      = case when artikel.Enhet = 'ST' then rot.Summa 
									 else rot.Summa * rot.Timpris end
				,currencyAmount = case when artikel.Enhet = 'ST' then rot.Summa 
									else rot.Summa * rot.Timpris  end
				,currencyCode   = 'SEK'
				,lineNumber     = rot.sequenceNumber
				,lineStatus     = 'N'
				,percentageSplit = 100
				,productDescription = artikel.DisplayName -- Roten har ju ingen beskrivning så vi skickar med artikel beskrivning.
				,productCode = artikel.Code
				,quantity =  case when artikel.Enhet = 'TIM' then rot.Summa else null end
				,sequenceNumber = rot.sequenceNumber
				,taxAmount = null -- Oklart. Om "tax" är moms, ska då beloppet med?
				,taxCode   = artikelgrupp.Momskod -- Jag tror det här är momskod. Väntar på svar från maria.
				,unit      = artikel.Enhet
				,unitPrice = case when artikel.Enhet = 'TIM' then rot.Timpris else null end
				,unitPriceC = case when artikel.Enhet = 'TIM' then rot.Timpris else null end
				,GL_Analysis_orderLineNumber = rot.sequenceNumber
				,GL_Analysis_orderNumber = rot.FakturaunderlagID
				,GL_Analysis_lineNumber = rot.sequenceNumber
				,GL_Analysis_accounting_dim4_attributeId = case when artikel.Code = 'ROTAVDR' then null else 'BF' end -- ROTAVDR har konteringsregeln: Endast konto.
				,GL_Analysis_accounting_dim4_dimValue = case when artikel.Code = 'ROTAVDR' then null else fk.ProjectCode end -- ROTAVDR har konteringsregeln: Endast konto.
				,GL_Analysis_accounting_dim7_attributeId = null
				,GL_Analysis_accounting_dim7_dimValue = null
				-- select * 
	    from
			#fakturaunderlag fk
			inner join insikt.FCObject_Fakturaunderlagsrader_Send_SalesOrder_ROT rot on
					rot.FakturaunderlagID = fk.fakturaunderlagID
			inner join dw.base_Artikel artikel on -- select * from dw.base_Artikel
					artikel.Code = rot.Artikel
			inner join dw.base_Artikelgrupp artikelgrupp on
					artikelgrupp.ArtikelgruppID = artikel.ArtikelgruppID
		union all
		select
			SA_SendSourceID = fk.SA_SendSourceId
			,orderNumber = fkRader.Property_Fakturaunderlag
			,Amount = fkRader.Property_Belopp_att_fakturera
			,currencyAmount = fkRader.Property_Belopp_att_fakturera
			,currencyCode = 'SEK'
			,lineNumber = fkRader.ID
			,lineStatus = 'N'
			,percentageSplit = 100
			,productDescription = fkRader.Property_Beskrivning
			,productCode = artikel.Code 
			,quantity = 1
			,sequenceNumber = null
			,taxAmount = null -- Oklart. Om "tax" är moms, ska då beloppet med?
			,taxCode = artikelgrupp.Momskod -- -- Jag tror det här är momskod. Väntar på svar från maria.
			,unit = artikel.Enhet
			,unitPrice = null
			,unitPriceC = null
			,GL_Analysis_orderLineNumber = fkRader.ID
			,GL_Analysis_orderNumber = fkRader.Property_Fakturaunderlag
			,GL_Analysis_lineNumber = fkRader.ID -- sätter den här ny som fkrader.ID, dvs samma linenumber som orderlines.
			,GL_Analysis_accounting_dim4_attributeId = 'BF'
			,GL_Analysis_accounting_dim4_dimValue = fk.ProjectCode
			,GL_Analysis_accounting_dim7_attributeId = case when motpart.Code is null then null else 'A28' end
			,GL_Analysis_accounting_dim7_dimValue = motpart.Code
			-- select *
		--into #Send_SalesOrders_Orderlines_Fact
		-- select * 
		from
			insikt.FCObject_Fakturaunderlagsrader fkRader
			inner join #fakturaunderlag fk on
					fk.fakturaunderlagID = fkRader.Property_Fakturaunderlag
			inner join dw.base_Artikel artikel on
					artikel.ArtikelID = fk.Artikel
			inner join dw.base_Artikelgrupp artikelgrupp on
					artikelgrupp.ArtikelgruppID = artikel.ArtikelgruppID
			left join dw.base_Motpart motpart on
					motpart.MotpartID = fk.Motpart

			where fkRader.Property_FakturaunderlagtypID <> 5

			
		
		

		drop table if exists #Send_SalesOrders_Orderlines
		select
			SA_SendSourceID = SA_SendSourceId
			,orderNumber = orderLinesFact.orderNumber
			,Amount = orderLinesFact.Amount
			,currencyAmount = orderLinesFact.currencyAmount
			,currencyCode = orderLinesFact.currencyCode
			,lineNumber = orderLinesFact.lineNumber
			,lineStatus = orderLinesFact.lineStatus
			,productDescription = orderLinesFact.productDescription
			,productCode = orderLinesFact.productCode -- vet ej, tar det som står i json.
			,quantity = orderLinesFact.quantity
			,sequenceNumber = orderLinesFact.sequenceNumber
			,taxAmount = orderLinesFact.taxAmount -- Det är väl 25% av beloppet antar jag?
			,taxCode = orderLinesFact.taxCode -- vet ej tar det som står.
			,unit = orderLinesFact.unit
			,unitPrice = orderLinesFact.unitPrice
			,unitPriceC = orderLinesFact.unitPriceC
			-- select *
		into #Send_SalesOrders_Orderlines
		from #Send_SalesOrders_Orderlines_Fact orderLinesFact
		

		-- Sync här till Send_SalesOrder_OrderLine
		exec app.SyncTable
					@SourceTable = '#Send_SalesOrders_Orderlines'
					,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders_OrderLines]'
					,@JoinColumns = 'SA_SendSourceID,orderNumber,lineNumber'
					,@DeleteMode = 3
		



		
		drop table if exists #Send_SalesOrders_Orderlines_GLAnalysis
		select
			SA_SendSourceID = orderLinesFact.SA_SendSourceID
			,orderLineNumber = orderLinesFact.GL_Analysis_orderLineNumber
			,orderNumber = orderLinesFact.GL_Analysis_orderNumber
			,percentageSplit = orderLinesFact.percentageSplit
			,lineNumber = orderLinesFact.GL_Analysis_lineNumber
			,accounting_dim4_attributeId = orderLinesFact.GL_Analysis_accounting_dim4_attributeId
			,accounting_dim4_dimValue = orderLinesFact.GL_Analysis_accounting_dim4_dimValue
			,accounting_dim7_attributeId =  case when orderLinesFact.productCode in ('KISMF','KISMM','KISOM','KITMM','KITOM') then orderlinesFact.GL_Analysis_accounting_dim7_attributeId else null end
			,accounting_dim7_dimValue = case when orderLinesFact.productCode in ('KISMF','KISMM','KISOM','KITMM','KITOM') then orderLinesFact.GL_Analysis_accounting_dim7_dimValue else null end
		-- select *
		into #Send_SalesOrders_Orderlines_GLAnalysis
		from
			#Send_SalesOrders_Orderlines_Fact orderLinesFact
		
		--select * from #Send_SalesOrders
		--select * from #Send_SalesOrders_Orderlines
		--select * from #Send_SalesOrders_Orderlines_GLAnalysis
		
		
		exec app.SyncTable
					@SourceTable = '#Send_SalesOrders_Orderlines_GLAnalysis'
					,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders_OrderLines_GLAnalysis]'
					,@JoinColumns = 'SA_SendSourceId,orderLineNumber, orderNumber,lineNumber'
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
