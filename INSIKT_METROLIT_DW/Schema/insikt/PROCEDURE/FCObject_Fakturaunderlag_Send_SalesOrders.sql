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
	
		--TEST declare @ObjectReferenceID int = 620
		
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
		where 
			(
				fkUnderlag.Property_Skicka = 1
				and fkUnderlag.ID = @ObjectReferenceID
			)
	

		-- select * from #fakturaunderlag
		
		
		-- Det här är för salesorder enligt JSON försäljningsorder excel filen.

		drop table if exists #Send_SalesOrders
		select 
		    [SA_SendSourceId] = fk.SA_SendSourceId-- Den ska med (vår interna)
		    ,[SA_SendStatusId] = -1 -- den ska med  (vår interna. Sätter -1 som vi har gjort i send_forcecast)
		    ,[companyId] = '34' -- den ska med TM i test, 34 i prod.
		    ,[externalReference] = fk.Märkning--fkUnderlag.Property_Er_referens -- Det här är märkning i unit4
			,[externalOrderId] = fk.SA_SendSourceId -- vi skickar med internt fakturanummer som vi sedan kan fånga upp i customerTransactions.
		    ,[orderDate] = getdate() --De vill ha då den skickas istället MBAB-166       --- den ska med. Men vad är order date i insikt då? Tar nu created date fkUnderlag.CreatedDate
		    ,[orderType] = 22 -- den ska med. Sätter = 22 enligt exempel. Hur ska detta sättas senare? saknar vi fält i insikt?
		    ,[customerId] = kund.Code  
		    ,[accountable] = fkUnderlag.Property_Er_referens -- det här är er ref i unit4.
		    ,[responsible] = ast.[Name] -- Bjanca ville att vi ska skicka hela namnet och inte code.
		    ,[salesPerson]  = null --fkUnderlag.Property_Vår_referens -- heter salesman i JSON formatet. Detta saknas i fakturaunderlaget? kör samma som responsible just nu.
		    ,[transactionType] = iif(fk.Kundtyp = 4, 'RO', '11') -- SKA ALLTID VARA 11 UTOM OM DET ÄR ROT = 'RO'.
			,[period] = app.MonthID(app.GetDateID(getdate())) --De vill ha då den skickas istället MBAB-166  -- den ska med men saknas i SA tabellen och vad är perioden i insikt. En specialare nu.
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
				fk.FakturaunderlagID = fkUnderlag.ID
			inner join dw.base_Kund kund on
				kund.KundID = fkUnderlag.Property_KundID
			inner join dw.base_Fakturaunderlagbetalningsvilkor fvilkor on
				fvilkor.FakturaunderlagbetalningsvilkorID = fkUnderlag.Property_FakturaunderlagbetalningsvilkorID
			inner join dw.base_Anställd ast on
				ast.AnställdID = fkUnderlag.Property_Vår_referens
			inner join dw.base_Fakturaunderlagbetalningsvilkor betalningsvilkor on
				betalningsvilkor.FakturaunderlagbetalningsvilkorID = fk.Betalningsvillkor


		-- select * from #Send_SalesOrders where transactionType = 'RO'
		
		-- Sync här till Send_SalesOrder

		-- Varning att synca över till denna tabell kommer då att skicka iväg en faktura till unit4.
		-- Därför kör vi alltid denna för en ObjectReferenceID som vi vet inte har skickats tidigare och som vi kan ta bort i unit4 efter testet.
		exec app.SyncTable
			@SourceTable = '#Send_SalesOrders'
			,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders]'
			,@JoinColumns = 'SA_SendSourceId'
			,@DeleteMode = 3



		-- select * from [INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders] where transactionType = 'RO'
		

		-- sales_orders_orderlines
		drop table if exists #Send_SalesOrders_OrderLines_Fact
		-- Vi måste hantera vardera underlag olika. Vi skapar en temp tabell men olika inserts.
		create table #Send_SalesOrders_OrderLines_Fact (
			SA_SendSourceID nvarchar(20),
			orderNumber int,
			Amount int,
			currencyAmount int,
			currencyCode nvarchar(20),
			lineNumber int,
			lineStatus CHAR(1),
			percentageSplit INT,
			productDescription nvarchar(max),
			productText nvarchar(max),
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
			GL_Analysis_accounting_dim5_attributeId nvarchar(50),
			GL_Analysis_accounting_dim5_dimValue nvarchar(50),
			GL_Analysis_accounting_dim7_attributeId nvarchar(50),
			GL_Analysis_accounting_dim7_dimValue nvarchar(50),
			PRIMARY KEY (SA_SendSourceID, lineNumber, orderNumber,GL_Analysis_orderLineNumber)
		);

		insert into #Send_SalesOrders_OrderLines_Fact (
			SA_SendSourceID,
			orderNumber,
			Amount,
			currencyAmount,
			currencyCode,
			lineNumber,
			lineStatus,
			percentageSplit,
			productDescription,
			productText,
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
			GL_Analysis_accounting_dim5_attributeId,
			GL_Analysis_accounting_dim5_dimValue,
			GL_Analysis_accounting_dim7_attributeId,
			GL_Analysis_accounting_dim7_dimValue 
		)
		select distinct
			SA_SendSourceID = fk.SA_SendSourceId
			,orderNumber = fk.fakturaunderlagID
			,Amount = case
				when rot.Timpris is null then rot.Summa
				else rot.Summa * rot.Timpris
			end
			,currencyAmount = case
				when rot.Timpris is null then rot.Summa
				else rot.Summa * rot.Timpris
			end
			,currencyCode   = 'SEK'
			,lineNumber     = rot.[lineNo]
			,lineStatus     = 'N'
			,percentageSplit = 100
			,productDescription = artikel.DisplayName -- Roten har ju ingen beskrivning så vi skickar med artikel beskrivning.
			,productText = 
						case
							when artikel.Code = 'ROTAVDR'
							then concat_ws(',', 
								nullif(ROT_Kund.[Personnummer 1], ''),
								nullif(ROT_Kund.[Namn 1], ''),
								nullif(concat(nullif(try_cast(ROT_Kund.[Andel 1] as int), 0), '%'), '%'),
								nullif(ROT_Kund.[Personnummer 2], ''),
								nullif(ROT_Kund.[Namn 2], ''),
								nullif(concat(nullif(try_cast(ROT_Kund.[Andel 2] as int), 0), '%'), '%'),
								nullif(ROT_Kund.[Personnummer 3], ''),
								nullif(ROT_Kund.[Namn 3], ''),
								nullif(concat(nullif(try_cast(ROT_Kund.[Andel 3] as int), 0), '%'), '%'),
								nullif(ROT_Kund.[Fastighetsbeteckning], ''),
								nullif(ROT_Kund.[flatnr], ''),
								nullif(ROT_Kund.[BRF Org nr], '')
							)
							else null
						end
			,productCode = artikel.Code
			,quantity = 1 -- MBAB-201
			,sequenceNumber = rot.[lineNo]
			,taxAmount = null -- Oklart. Om "tax" är moms, ska då beloppet med?
			,taxCode   = artikelgrupp.Momskod -- Jag tror det här är momskod. Väntar på svar från maria.
			,unit      = artikel.Enhet
			,unitPrice = rot.Timpris
			,unitPriceC = rot.Timpris
			,GL_Analysis_orderLineNumber = rot.[lineNo]
			,GL_Analysis_orderNumber = rot.FakturaunderlagID
			,GL_Analysis_lineNumber = rot.[lineNo]
			,GL_Analysis_accounting_dim4_attributeId = case when artikel.Code = 'ROTAVDR' then null else 'BF' end -- ROTAVDR har konteringsregeln: Endast konto.
			,GL_Analysis_accounting_dim4_dimValue = case when artikel.Code = 'ROTAVDR' then null else fk.ProjectCode end -- ROTAVDR har konteringsregeln: Endast konto.
			,GL_Analysis_accounting_dim5_attributeId = '34' -- MBAB-201
			,GL_Analysis_accounting_dim5_dimValue = cast(rot.Timmar as int) -- MBAB-201
			,GL_Analysis_accounting_dim7_attributeId = null
			,GL_Analysis_accounting_dim7_dimValue = null
		-- select * 
	    from
			#fakturaunderlag fk
			inner join (
				select *,
					[lineNo] = row_number() over (                 ---Lösning som behövdes för att inte få duplikat vid två fakturaunderlagsrader hos en ROT.
								partition by FakturaunderlagID
								order by ID, sequenceNumber)
				from insikt.FCObject_Fakturaunderlagsrader_Send_SalesOrder_ROT
			) rot on 
				rot.FakturaunderlagID = fk.fakturaunderlagID
			inner join dw.base_Artikel artikel on
				artikel.Code = rot.Artikel
			inner join dw.base_Artikelgrupp artikelgrupp on
				artikelgrupp.ArtikelgruppID = artikel.ArtikelgruppID
			left join dw.base_ROT_Kund ROT_Kund on
				ROT_Kund.[Personnummer 1] = rot.Property_Personnummer_1
				and ROT_Kund.[Lägenhetsnummer] = rot.Property_Lägenhetsnummer
				and isnull(ROT_Kund.IsDeleted,0) = 0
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
			,productDescription = coalesce(
					nullif(ltrim(rtrim(fkRader.Property_Beskrivning)), ''),
					case when uKost.FCObjectID  is not null then uKost.Property_Namn
						 when uTid.FCObjectID   is not null then uTid.Property_Namn
						 when uBplan.FCObjectID is not null then uBplan.Namn
						 when äta.FCObjectID    is not null then äta.Property_nr + ': ' + äta.Property_Namn
						 else 'Ej angivet' end
				)
			,productText = null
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
            ,GL_Analysis_accounting_dim5_attributeId = null
			,GL_Analysis_accounting_dim5_dimValue = null
			,GL_Analysis_accounting_dim7_attributeId = case when motpart.Code is null then null else 'A28' end
			,GL_Analysis_accounting_dim7_dimValue = motpart.Code
			-- select *
		--into #Send_SalesOrders_Orderlines_Fact
		-- select * 
		from
			insikt.FCObject_Fakturaunderlagsrader fkRader
			inner join #fakturaunderlag fk on
					fk.fakturaunderlagID = fkRader.Property_Fakturaunderlag
			left join insikt.FCObject_Fakturaunderlag_Underlag_Kostnader uKost on
					uKost.FCObjectID = fkRader.Property_Underlag
			left join insikt.FCObject_Fakturaunderlag_Underlag_Tid uTid on
					uTid.FCObjectID = fkRader.Property_Underlag
			left join insikt.FCObject_Fakturaunderlag_Underlag_Betalplan uBplan on
					uBplan.FCObjectID = fkRader.Property_Underlag
			left join insikt.FCObject_Fakturaunderlag_Underlag_ROT rot on
					rot.FCObjectID = fkRader.Property_Underlag
			left join insikt.FCObject_ÄTA äta on
					äta.FCObjectID = fkRader.Property_Underlag
			inner join dw.base_Artikel artikel on
					artikel.ArtikelID = fk.Artikel
			inner join dw.base_Artikelgrupp artikelgrupp on
					artikelgrupp.ArtikelgruppID = artikel.ArtikelgruppID
			left join dw.base_Motpart motpart on
				motpart.MotpartID = fk.Motpart
			where 
				fkRader.Property_FakturaunderlagtypID <> 5

		-- select * from #Send_SalesOrders_OrderLines_Fact

		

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
			,productText = orderLinesFact.productText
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
		
		-- select * from #Send_SalesOrders_Orderlines_Fact orderLinesFact

		-- select * from #Send_SalesOrders_Orderlines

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
			,accounting_dim5_attributeId =  orderLinesFact.GL_Analysis_accounting_dim5_attributeId -- MBAB-201
			,accounting_dim5_dimValue = orderLinesFact.GL_Analysis_accounting_dim5_dimValue -- MBAB-201
			,accounting_dim7_attributeId =  case when orderLinesFact.productCode in ('KISMF','KISMM','KISOM','KITMM','KITOM') then orderlinesFact.GL_Analysis_accounting_dim7_attributeId else null end
			,accounting_dim7_dimValue = case when orderLinesFact.productCode in ('KISMF','KISMM','KISOM','KITMM','KITOM') then orderLinesFact.GL_Analysis_accounting_dim7_dimValue else null end
		-- select *
		into #Send_SalesOrders_Orderlines_GLAnalysis
		from
			#Send_SalesOrders_Orderlines_Fact orderLinesFact
		
		--select * from #Send_SalesOrders
		--select * from #Send_SalesOrders_Orderlines
		-- select * from #Send_SalesOrders_Orderlines_GLAnalysis
		
		
		exec app.SyncTable
			@SourceTable = '#Send_SalesOrders_Orderlines_GLAnalysis'
			,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders_OrderLines_GLAnalysis]'
			,@JoinColumns = 'SA_SendSourceId,orderLineNumber, orderNumber,lineNumber'
			,@DeleteMode = 3
	
	-- select productText from [INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders_OrderLines_GLAnalysis]
		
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
