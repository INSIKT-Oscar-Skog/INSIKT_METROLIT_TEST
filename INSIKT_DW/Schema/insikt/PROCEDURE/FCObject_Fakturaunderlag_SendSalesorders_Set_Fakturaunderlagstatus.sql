

CREATE proc [insikt].[FCObject_Fakturaunderlag_SendSalesorders_Set_Fakturaunderlagstatus]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
	,@CallFromSA bit = 0
	,@CallFromEventValidation bit = 0
	,@CallFromDW bit = 0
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
			,@EventTitle = 'FCObject_Fakturaunderlag_SendSalesorders_Set_Fakturaunderlagstatus'
			,@Description = '' 






--declare @ObjectReferenceID int = 24 --21 är Faktura ROT kund 1 test, 20 är Bygatan underlag tid 1


--declare @CallFromSA bit = 0 -- call från SA. Dvs när agentjobbet har skickat till unit4. Sätter fakturaunderlagstatus = 4
--declare @CallFromEventValidation bit = 0 -- call från eventvalidation. Dvs per rad så sätter vi fakturaunderlag och dess underlag till IsReadOnly samt fakturaunderlagstatus 3
--declare @CallFromDW bit = 0  -- call från DW. Inte bästa namnet kanske (som callfromsa), men den här kommer fungera under nattladdningen som då hämtar external_order_id från unit4 och sätter fakturaunderlagstatusen till 5 (fakturerad).



drop table if exists #Property_Underlag
drop table if exists #underlagsRader

create table #Property_Underlag(FCProjectID int, Property_Underlag int,Property_Fakturaunderlag int,INSIKT_Fakturanummer int, SA_SendSourceStatus int,customerTransaction_Invoice_Invoicenumber nvarchar(50)) 

create table #underlagsRader(FCProjectID int, FCObjectID int,KoppladRad_FCObjectID int, SA_SendSourceStatus int)


if(@CallFromEventValidation = 1)
begin


	--declare @ObjectReferenceID int = 55

	insert into #Property_Underlag(FCProjectID, Property_Underlag,Property_Fakturaunderlag,INSIKT_Fakturanummer, SA_SendSourceStatus,customerTransaction_Invoice_Invoicenumber)
	select
		FCProjectID = fkRad.FCProjectID
		,Property_Underlag = fkRad.Property_Underlag
		,Property_Fakturaunderlag = fkRad.Property_Fakturaunderlag
		,INSIKT_Fakturanummer = fkUnderlag.Property_Nr
		,SA_SendSourceStatus = NULL
		,customerTransaction_Invoice_Invoicenumber = NULL
		-- select * 
	from
		insikt.FCObject_Fakturaunderlagsrader fkRad
		inner join insikt.FCObject_Fakturaunderlag fkUnderlag on
			fkUnderlag.ID = fkRad.Property_Fakturaunderlag
	where
		Property_Fakturaunderlag = @ObjectReferenceID


	insert into #underlagsRader(FCProjectID, FCObjectID,KoppladRad_FCObjectID,SA_SendSourceStatus)
	select
		FCProjectID = f.FCProjectID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.KoppladRad_FCObjectID
		,SA_SendSourceStatus = NULL
	--select * 
	from
		insikt.FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag f
		inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Underlag = f.FCObjectID
			and pUnderlag.FCProjectID = f.FCProjectID
	union all
	select
		FCProjectID = f.FCProjectID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.FCObjectID -- samma som fcobject i det manuella fallet då den inte är med i underlag.
		,SA_SendSourceStatus = NULL
	--select * 
	from 
		insikt.FCObject_Fakturaunderlagsrader f
		inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Fakturaunderlag = f.Property_Fakturaunderlag
			and pUnderlag.FCProjectID = f.FCProjectID
	where 
		Property_FakturaunderlagtypID = 100

	--- Casen är nu bara vid test. 

	update f
          set [Property_FakturaunderlagstatusID] = 3 --case when f.[Property_FakturaunderlagstatusID] = 1 then 3 else 1 end--Håller på att skickas
              ,[IsReadOnly] = 1
		  -- select * 
          from [insikt].[FCObject_Fakturaunderlag] f
	  inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Fakturaunderlag = f.ID
			and pUnderlag.FCProjectID = f.FCProjectID
        
          
          update fRad
          set [IsReadOnly] = 1 --case when frad.IsReadOnly = 0 then 1 else 0 end --Lås skrivbarheten
	  -- select * 
          from [insikt].[FCObject_Fakturaunderlagsrader] fRad
	  inner join #underlagsRader uRader on
			urader.KoppladRad_FCObjectID = frad.FCObjectID
			and uRader.FCProjectID = frad.FCProjectID
          


	update rot
		set rot.IsReadOnly = 1 --case when rot.IsReadOnly = 0 then 1 else 0 end
	from
		insikt.FCObject_Fakturaunderlag_Underlag_ROT rot
		inner join #underlagsRader u on
				rot.FCObjectID = u.FCObjectID
			and rot.FCProjectID = u.FCProjectID

	update tid
		set tid.IsReadOnly = 1 -- case when tid.IsReadOnly = 0 then 1 else 0 end
			,tid.[Property_FakturaunderlagstatusID] = 3 --case when tid.[Property_FakturaunderlagstatusID] = 2 then 3 else 2 end
	
	--- select * 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Tid tid
		inner join #underlagsRader u on
				tid.FCObjectID = u.FCObjectID
			and tid.FCProjectID = u.FCProjectID

	

	update kostnader 
		set kostnader.IsReadOnly = 1 --case when kostnader.IsReadOnly = 0 then 1 else 0 end
			,kostnader.[Property_FakturaunderlagstatusID] = 3 --case when kostnader.[Property_FakturaunderlagstatusID] = 2 then 3 else 2 end
	-- select *
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Kostnader kostnader
		inner join #underlagsRader u on
				kostnader.FCObjectID = u.FCObjectID
			and kostnader.FCProjectID = u.FCProjectID

	update bplan
		set bplan.IsReadOnly =  1 --case when bplan.IsReadOnly = 0 then 1 else 0 end
			,bplan.[FakturaunderlagstatusID] = 3 --case when bplan.[FakturaunderlagstatusID] = 2 then 3 else 2 end
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Betalplan bplan
		inner join #underlagsRader u on
				bplan.FCObjectID = u.FCObjectID
			and bplan.FCProjectID = u.FCProjectID



	-- sätta fakturanummer (insikt nr) på kostnader i fcobject_kostnare
	--update kst
	--	set kst.Property_FakturaunderlagID = underlag.INSIKT_Fakturanummer
	--		--,kst.IsReadOnly = 1
	--		-- select * 
	--from
	--	insikt.FCObject_Kostnader kst
	--	inner join insikt.FCObject_Fakturaunderlag_Underlag_Kostnadsrader kstRad on
	--		kstRad.Property_Referensnyckel = kst.Property_Referensnyckel
	--		and kstRad.Property_Inkludera = 1
	--	inner join insikt.FCObject_Fakturaunderlag_Underlag_Kostnader underlagKst on
	--		underlagKst.ID = kstRad.Property_Underlag_kostnader
	--	inner join #underlagsRader underlagsRader on
	--			underlagKst.FCObjectID = underlagsRader.FCObjectID
	--		and underlagKst.FCProjectID = underlagsRader.FCProjectID
	--	inner join #Property_Underlag underlag on
	--			underlagsRader.FCObjectID = underlagsRader.FCObjectID
	--where
	--	isnull(kst.IsDeleted,0) = 0 -- Den här kommer ju inte behövas sen? Vi ska väl inte ha IsDeleted = 1 rader. Dom tar vi väl bort?
	--
	--
	--
	--	-- sätta fakturanummer (insikt nr) på tider i fcobject_tider
	--update tid
	--	set --tid.IsReadOnly = 1
	--		tid.Property_FakturaunderlagID = underlag.INSIKT_Fakturanummer
	--from
	--	insikt.FCObject_Tider tid
	--	inner join insikt.FCObject_Fakturaunderlag_Underlag_Tidrader tidRad on
	--		tidRad.Property_Referensnyckel = tid.Property_Referensnyckel
	--		and tidRad.Property_Inkludera = 1
	--	inner join insikt.FCObject_Fakturaunderlag_Underlag_Tid underlagTid on
	--		underlagTid.ID = tidRad.Property_Underlag_tid
	--	inner join #underlagsRader underlagsRader on
	--			underlagTid.FCObjectID = underlagsRader.FCObjectID
	--		and underlagTid.FCProjectID = underlagsRader.FCProjectID
	--	inner join #Property_Underlag underlag on
	--			underlagsRader.FCObjectID = underlagsRader.FCObjectID



end

if(@CallFromSA = 1)
begin

	-- todo: Vi skulle kunna göra en check mot vilka har redan statusen fakturerad?

	insert into #Property_Underlag(FCProjectID, Property_Underlag,Property_Fakturaunderlag,INSIKT_Fakturanummer,SA_SendSourceStatus,customerTransaction_Invoice_Invoicenumber)
	select 
		FCProjectID = fakturaRader.FCProjectID
		,Property_Underlag = fakturaRader.Property_Underlag
		,Property_Fakturaunderlag = fakturaRader.Property_Fakturaunderlag
		,INSIKT_Fakturanummer = null
		,SA_SendSourceStatus = SASendSalesOrders.SA_SendStatusId
		,customerTransaction_Invoice_Invoicenumber = NULL
		-- select * 
	from insikt.FCObject_Fakturaunderlagsrader fakturaRader
		inner join insikt.FCObject_Fakturaunderlag fakturaUnderlag on
				fakturaUnderlag.ID = fakturaRader.Property_Fakturaunderlag
		inner join [INSIKT_METROLIT_SA].unit4.send_salesorders SASendSalesOrders on
				SASendSalesOrders.SA_SendSourceID = fakturaUnderlag.Property_Internt_fakturanummer
	where
		SASendSalesOrders.companyId = N'34'
		and SASendSalesOrders.SA_SendStatusId in (-100,100)


	insert into #underlagsRader(FCProjectID, FCObjectID,KoppladRad_FCObjectID,SA_SendSourceStatus)
	select
		FCProjectID = f.FCProjectID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.KoppladRad_FCObjectID
		,SA_SendSourceStatus = pUnderlag.SA_SendSourceStatus
	--select * 
	from
		insikt.FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag f
		inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Underlag = f.FCObjectID
			and pUnderlag.FCProjectID = f.FCProjectID

	-- manuella kan vi skippa i den här updaten.
	--union all
	--select
	--	FCProjectID = f.FCProjectID
	--	,FCObjectID = f.FCObjectID
	--	,KoppladRad_FCObjectID = f.FCObjectID -- samma som fcobject i det manuella fallet då den inte är med i underlag.
	----select * 
	--from 
	--	insikt.FCObject_Fakturaunderlagsrader f
	--	inner join #Property_Underlag pUnderlag on
	--		pUnderlag.Property_Fakturaunderlag = f.Property_Fakturaunderlag
	--		and pUnderlag.FCProjectID = f.FCProjectID
	--where 
	--	Property_FakturaunderlagtypID = 100

	-- updates. Statusar ska bli = 4 (skickad).
	update f
          set [Property_FakturaunderlagstatusID] = case when punderlag.SA_SendSourceStatus = 100 then 4 else 7 end 
		  -- select * 
          from [insikt].[FCObject_Fakturaunderlag] f
	  inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Fakturaunderlag = f.ID
			and pUnderlag.FCProjectID = f.FCProjectID
		where f.Property_FakturaunderlagstatusID in (3,7)
        
          
          

	update tid
		set tid.[Property_FakturaunderlagstatusID] = case when u.SA_SendSourceStatus = 100 then 4 else 7 end 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Tid tid
		inner join #underlagsRader u on
				tid.FCObjectID = u.FCObjectID
			and tid.FCProjectID = u.FCProjectID
		where tid.Property_FakturaunderlagstatusID in (3,7)

		

	update kostnader 
		set kostnader.[Property_FakturaunderlagstatusID] = case when u.SA_SendSourceStatus = 100 then 4 else 7 end 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Kostnader kostnader
		inner join #underlagsRader u on
				kostnader.FCObjectID = u.FCObjectID
			and kostnader.FCProjectID = u.FCProjectID
		where kostnader.Property_FakturaunderlagstatusID in (3,7)

	update bplan
		set bplan.[FakturaunderlagstatusID] = case when u.SA_SendSourceStatus = 100 then 4 else 7 end 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Betalplan bplan
		inner join #underlagsRader u on
				bplan.FCObjectID = u.FCObjectID
			and bplan.FCProjectID = u.FCProjectID
	where bplan.FakturaunderlagstatusID in (3,7)



end


if(@CallFromDW = 1)
begin
	-- external order id (vårat interna fakturanummer kommer att finnas i invoice_description i customer transactions)


	
	insert into #Property_Underlag(FCProjectID, Property_Underlag,Property_Fakturaunderlag,INSIKT_Fakturanummer,SA_SendSourceStatus, customerTransaction_Invoice_Invoicenumber)
	select
		frad.FCProjectID
		,Property_Underlag
		,Property_Fakturaunderlag
		,INSIKT_Fakturanummer = null
		,SA_SendSourceStatus = NULL
		,customerTransaction_Invoice_Invoicenumber = saCustomerTransaction.invoice_invoiceNumber
		-- select * 
	from
		insikt.FCObject_Fakturaunderlagsrader frad
		inner join insikt.FCObject_Fakturaunderlag underlag on
			underlag.ID = frad.Property_Fakturaunderlag
		inner join [INSIKT_METROLIT_SA].[unit4].[CustomerTransactions] saCustomerTransaction on
			underlag.Property_Internt_fakturanummer = saCustomerTransaction.invoice_invoiceDescription

	-- select * from #Property_Underlag

	insert into #underlagsRader(FCProjectID, FCObjectID,KoppladRad_FCObjectID,SA_SendSourceStatus)
	select
		FCProjectID = f.FCProjectID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.KoppladRad_FCObjectID
		,SA_SendSourceStatus = NULL
	--select * 
	from
		insikt.FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag f
		inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Underlag = f.FCObjectID
			and pUnderlag.FCProjectID = f.FCProjectID

	union all

	select
		FCProjectID = f.FCProjectID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.FCObjectID -- samma som fcobject i det manuella fallet då den inte är med i underlag.
		,SA_SendSourceStatus = NULL
	--select * 
	from 
		insikt.FCObject_Fakturaunderlagsrader f
		inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Fakturaunderlag = f.Property_Fakturaunderlag
			and pUnderlag.FCProjectID = f.FCProjectID
	where 
		Property_FakturaunderlagtypID = 100


		
	--
	-- Sätta fakturaunderlag och dess underlag till fakturerad (5) samt sätta fakturanummer från unit4 på fakturaunderlaget och dess underlag.
	--
	update f
    set
		[Property_FakturaunderlagstatusID] = 5 -- Fakturerad
		,[Property_fakturanummer] = punderlag.customerTransaction_Invoice_Invoicenumber
	-- select * 
    from 
		[insikt].[FCObject_Fakturaunderlag] f
	  	inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Fakturaunderlag = f.ID
			and pUnderlag.FCProjectID = f.FCProjectID

	--
	-- Tid
	--
	update tid
	set tid.[Property_FakturaunderlagstatusID] = 5 -- Fakturerad
	-- select * 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Tid tid
		inner join #underlagsRader u on
			tid.FCObjectID = u.FCObjectID
			and tid.FCProjectID = u.FCProjectID

		
	--
	-- Kostnader
	--
	update kostnader 
	set kostnader.[Property_FakturaunderlagstatusID] = 5 -- Fakturerad
	-- select * 
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Kostnader kostnader
		inner join #underlagsRader u on
			kostnader.FCObjectID = u.FCObjectID
			and kostnader.FCProjectID = u.FCProjectID

	--
	-- Betalplan
	--
	update bplan
	set bplan.[FakturaunderlagstatusID] = 5 -- Fakturerad
	from
		insikt.FCObject_Fakturaunderlag_Underlag_Betalplan bplan
		inner join #underlagsRader u on
			bplan.FCObjectID = u.FCObjectID
			and bplan.FCProjectID = u.FCProjectID
	
	--
	-- ÄTA
	--
	update äta
	set äta.[Property_Kvar_att_fakturera] = isnull(äta.Property_Avtalat, 0) - isnull(fur.Property_Belopp_att_fakturera, 0)
	-- select *
	from
		insikt.FCObject_ÄTA äta
		inner join #underlagsRader u on
			äta.FCObjectID = u.FCObjectID
			and äta.FCProjectID = u.FCProjectID
		left join insikt.FCObject_Fakturaunderlagsrader fur on
			fur.Property_Underlag = äta.FCObjectID
			and fur.FCProjectID = äta.FCProjectID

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

