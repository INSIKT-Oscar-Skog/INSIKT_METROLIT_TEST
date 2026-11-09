SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [insikt].[FCObject_Fakturaunderlag_Send_Attachement]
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
			,@EventTitle = 'FCObject_Fakturaunderlag_Send_Attachement'
			,@Description = '' 





-- 20 är underlag tid 1

--select * from insikt.FCObject_Fakturaunderlag
declare @BolagCode nvarchar(10) = N'34'

--declare @ObjectReferenceID int = 22


drop table if exists #salesOrderResponse
-- select 
-- 		SA_BatchID = salesOrderResponse.SA_BatchID
-- 		,SA_SendSourceId = salesOrdersLog.SA_SendSourceId
-- 		,orderNumber_response = salesOrderResponse.orderNumber
-- 		,FakturaunderlagID_DW = fkUnderlag.ID
-- into #salesOrderResponse
-- -- select *
-- from [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_Response salesOrderResponse
-- inner join [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_log salesOrdersLog on
-- 	salesOrderResponse.SA_BatchID = salesOrdersLog.SA_BatchID
-- inner join insikt.FCObject_Fakturaunderlag fkUnderlag on
-- 	fkUnderlag.Property_Internt_fakturanummer = salesOrdersLog.SA_SendSourceId
-- left join [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_Attatchment sendAttatchment on
-- 	sendAttatchment.orderNumber = salesOrdersLog.SA_SendSourceId

-- where
-- 	salesOrdersLog.SA_SendStatusID = 100
-- 	and sendAttatchment.orderNumber is null
-- 	and isnull(fkUnderlag.IsDeleted, 0) = 0
	--and fkUnderlag.ID = @ObjectReferenceID

-- select * from #salesOrderResponse where SA_SendSourceId = 


;with cte as (
   select 
       SA_BatchID = salesOrderResponse.SA_BatchID
       ,SA_SendSourceId = salesOrdersLog.SA_SendSourceId
       ,orderNumber_response = salesOrderResponse.orderNumber
       ,FakturaunderlagID_DW = fkUnderlag.ID
       ,rn = row_number() over (partition by fkUnderlag.ID order by salesOrderResponse.SA_BatchID desc)
   from [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_Response salesOrderResponse
   inner join [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_log salesOrdersLog on
       salesOrderResponse.SA_BatchID = salesOrdersLog.SA_BatchID
   inner join insikt.FCObject_Fakturaunderlag fkUnderlag on
       fkUnderlag.Property_Internt_fakturanummer = salesOrdersLog.SA_SendSourceId
   left join [INSIKT_METROLIT_SA].unit4.Send_SalesOrders_Attatchment sendAttatchment on
       sendAttatchment.orderNumber = salesOrdersLog.SA_SendSourceId
   where
       salesOrdersLog.SA_SendStatusID = 100
       and sendAttatchment.orderNumber is null
	   and isnull(fkUnderlag.IsDeleted, 0) = 0
)
select SA_BatchID, SA_SendSourceId, orderNumber_response, FakturaunderlagID_DW
into #salesOrderResponse
from cte where rn = 1                    ---Vissa fakturaunderlag har skickats till Unit4 två gånger och har fått två olika orderNumber_response blir duplicerade rader i #salesOrderResponse, mest logiska är nog kanske att ta den senaste





drop table if exists #Send_InvoiceBasis_Attatchment
select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) -- Se exempelvis Faktura ÄTA test.pdf för 3:290 underlaget.
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = fakturaunderlag.[Property_Namn] + docdata.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	into #Send_InvoiceBasis_Attatchment
	-- select * 
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fakturaunderlag.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	
	where 
		--fakturaunderlag.[ID] = @ObjectReferenceID and
        --Denna del kan justeras efter INSIKT kommer med uppdatering så vi kan identifiera vilka rader som kommer från anpassad export
		doc.[Name] like CAST(fakturaunderlag.[Property_Nr] as nvarchar(50)) + ' - ' + fakturaunderlag.[Property_Namn] + ' - ' + 'Fakturaunderlag' + '%'
		and doc.[FileType] = '.pdf'
		

	--
	 union

	--Bifogade filer på fakturaunderlag (Förutom genererade fakturaunderlag)
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	-- select *
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fakturaunderlag.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where 
        --fakturaunderlag.[ID] = @ObjectReferenceID and
        --Denna del kan justeras efter INSIKT kommer med uppdatering så vi kan identifiera vilka rader som kommer från anpassad export
		doc.[Name] not like CAST(fakturaunderlag.[Property_Nr] as nvarchar(50)) + ' - ' + fakturaunderlag.[Property_Namn] + ' - ' + 'Fakturaunderlag' + '%'
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

	-- select * from #Send_InvoiceBasis_Attatchment where SA_SendSourceId = '1:123:859'

    union

    --Bifogade filer på fakturaunderlagsrader
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on 
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = fakturaunderlagsrad.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where 
        --fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

    union

	--Bilagor kostnader
	select distinct
		[SA_SendSourceId] =  concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] kostnad on 
			kostnad.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = kostnad.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(kostnad.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

	union
    
	--Bilagor kostnadsrader
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] kostnad on 
			kostnad.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] kostnadrader on 
			kostnadrader.[Property_Underlag_kostnader] = kostnad.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = kostnadrader.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(kostnad.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

	union

	--Bilagor leverantörsfakturor på kostnadsrader -- Här är det kanske ett problem
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) -- vi måste utöka SA_SendSourceId i unit4.SendSalesOrders_Attachment då doc.ID från unit4 är uniqueidentifier (DVS LÅNG NVARCHAR)
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = doc.[title]
		,[fileContent] = doc.[fileContent]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] fk on 
			fk.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] kostnadsrader on 
			kostnadsrader.[Property_Underlag_kostnader] = fk.[ID]
		inner join [INSIKT_METROLIT_SA].unit4.DocumentArchive da on
			da.index2 = SUBSTRING(kostnadsrader.Property_Referensnyckel, CHARINDEX(':',kostnadsrader.Property_Referensnyckel)+1,len(kostnadsrader.Property_Referensnyckel))
		inner join [INSIKT_METROLIT_SA].unit4.Documents doc on
			doc.id = da.docGuid
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		kostnadsrader.[Property_Inkludera] = 1
		and 
		(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(kostnadsrader.[IsDeleted], 0) = 0
		)	
	
	

	---- HÄR ÄR JAG!

    union

	--Bilagor tid
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] tid on 
			tid.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = tid.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(tid.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

	union

	--Bilagor tidrader
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] tid on 
			tid.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tidrader] tidrader on 
			tidrader.[Property_Underlag_tid] = tid.[ID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = tidrader.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(tidrader.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0

	union 

	--Bilagor äta ÄTA SKA INTE MED. BRAA SÅNT SOM ÄR PÅ FAKTURAUNDERLAGET bc\triandori
	--select
	--	[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
	--	,[SA_SendStatusId] = -1
	--	,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
	--	,[companyId] = @BolagCode
	--	,[fileName] = left(doc.[Name], 45) + doc.[FileType]
	--	,[fileContent] = docData.[Data]
	--	,[docType] = 'OBD_IKATT'
	--	,[mimeType] = 'application/pdf'
	--	,[title] = fakturaunderlag.Property_Namn
	--	,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	---- select * 
	--from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
	--	inner join #salesOrderResponse salesOrderResponse on
	--		salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
	--	inner join [dw].[base_FCProject] fcp on 
	--		fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
	--	inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
	--		fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
	--	inner join [insikt].[FCObject_ÄTA] äta on 
	--		äta.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
	--	inner join [INSIKT_METROLIT_DW].insikt.FCProject_Versions fcpVersion on -- lagt till detta då dokument kan ändras mellan versioner? bc\triandori
	--		fcpVersion.FCProjectID = äta.FCProjectID
	--		and fcpVersion.FCVersionID = äta.FCVersionID
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
	--		fcDoc.[FCObjectID] = äta.[FCObjectID]
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
	--		doc.[ID] = fcDoc.[DocumentID]
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
	--		docRev.[DocumentID] = doc.[ID]
	--		and docRev.[IsLatestRevision] = 1
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
	--		docData.[ID] = docRev.[DocumentDataID]
	--where
	--	--fakturaunderlag.[ID] = @ObjectReferenceID
	--	--and 
	--	--(
	--		ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
	--		and ISNULL(äta.[IsDeleted], 0) = 0
	--	--)
	--	and doc.[FileType] = '.pdf'
	--	and doc.[IsDeleted] = 0
	--
	--
	--union
	--
	----Bilagor äta rader
	--select
	--	[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
	--	,[SA_SendStatusId] = -1
	--	,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
	--	,[companyId] = @BolagCode
	--	,[fileName] = left(doc.[Name], 45) + doc.[FileType]
	--	,[fileContent] = docData.[Data]
	--	,[docType] = 'OBD_IKATT'
	--	,[mimeType] = 'application/pdf'
	--	,[title] = fakturaunderlag.Property_Namn
	--	,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	--from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
	--	inner join #salesOrderResponse salesOrderResponse on
	--		salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
	--	inner join [dw].[base_FCProject] fcp on 
	--		fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
	--	inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
	--		fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
	--	inner join [insikt].[FCObject_ÄTA] äta on 
	--		äta.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
	--	inner join [insikt].[FCObject_ÄTA_rader] ätarader on
	--		ätarader.[Property_ÄTA] = äta.[ID]
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
	--		fcDoc.[FCObjectID] = ätarader.[FCObjectID]
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
	--		doc.[ID] = fcDoc.[DocumentID]
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
	--		docRev.[DocumentID] = doc.[ID]
	--		and docRev.[IsLatestRevision] = 1
	--	inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
	--		docData.[ID] = docRev.[DocumentDataID]
	--where
	--	--fakturaunderlag.[ID] = @ObjectReferenceID
	--	--and 
	--	--(
	--		ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
	--		and ISNULL(ätarader.[IsDeleted], 0) = 0
	--	--)
	--	and doc.[FileType] = '.pdf'
	--	and doc.[IsDeleted] = 0
	--
    --union

    --Bilagor lyftplan
	select
		[SA_SendSourceId] = concat_ws(':',fakturaunderlag.[Property_Internt_fakturanummer],doc.ID) 
		,[SA_SendStatusId] = -1
		,[orderNumber] = fakturaunderlag.[Property_Internt_fakturanummer]
		,[companyId] = @BolagCode
		,[fileName] = left(doc.[Name], 45) + doc.[FileType]
		,[fileContent] = docData.[Data]
		,[docType] = 'OBD_IKATT'
		,[mimeType] = 'application/pdf'
		,[title] = isnull(fakturaunderlag.Property_Namn, 'Ej angivet')
		,[indexes_json] = JSON_ARRAY(JSON_OBJECT('sequenceNo':1, 'indexValue':@BolagCode),JSON_OBJECT('sequenceNo': 2, 'indexValue': salesOrderResponse.orderNumber_response))
	from [insikt].[FCObject_Fakturaunderlag] fakturaunderlag
		inner join #salesOrderResponse salesOrderResponse on
			salesOrderResponse.FakturaunderlagID_DW = fakturaunderlag.ID
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = fakturaunderlag.[FCProjectID]
		inner join [insikt].[FCObject_Fakturaunderlagsrader] fakturaunderlagsrad on
			fakturaunderlagsrad.[Property_Fakturaunderlag] = fakturaunderlag.[ID]
		inner join [insikt].[FCObject_Betalplan_Tidsbunden] lyftplan on 
			lyftplan.[FCObjectID] = fakturaunderlagsrad.[Property_Underlag]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectDocument] fcDoc on 
			fcDoc.[FCObjectID] = lyftplan.[FCObjectID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[Document] doc on 
			doc.[ID] = fcDoc.[DocumentID]
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentRevision] docRev on 
			docRev.[DocumentID] = doc.[ID]
			and docRev.[IsLatestRevision] = 1
		inner join [INSIKT_METROLIT_SYS].[dbo].[DocumentData] docData on 
			docData.[ID] = docRev.[DocumentDataID]
	where
		--fakturaunderlag.[ID] = @ObjectReferenceID
		--and 
		--(
			ISNULL(fakturaunderlagsrad.[IsDeleted], 0) = 0
			and ISNULL(lyftplan.[IsDeleted], 0) = 0
		--)
		and doc.[FileType] = '.pdf'
		and doc.[IsDeleted] = 0



	-- select * from #Send_InvoiceBasis_Attatchment where SA_SendSourceId = '1:123:859'


	exec app.SyncTable
					@SourceTable = '#Send_InvoiceBasis_Attatchment'
					,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_SalesOrders_Attatchment]'
					,@JoinColumns = 'SA_SendSourceId,CompanyID, fileName' 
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
