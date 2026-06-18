SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE view [insikt].[FCObject_Inköp_Combo] as

 With Combos as (

	select distinct
		[FCProjectID] = kalkyl.[FCProjectID]
		,[FCVersionID] = kalkyl.[FCVersionID]
		,[KontoID] = kalkyl.[KontoID]
		,[IncUpdate] = 0
	from [dw].[fact_Projekt_Budget] kalkyl

	--select * From insikt_ro_dw.dw.fact_Projekt_Kalkyl_Calc

	union

	select distinct
		[FCProjectID] = FactCDC.[FCProjectID]
		,[FCVersionID] = FactCDC.[FCVersionID]
		,[KontoID] = FactCDC.[KontoID]
		,[IncUpdate] = 1
	from [dw].[fact_Projekt_Budget_FactCDC] FactCDC

	union

	select distinct
		[FCProjectID] = ÄTA.[FCProjectID]
		,[FCVersionID] = ÄTA.[FCVersionID]
		,[KontoID] = ÄTA.[KontoID]
		,[IncUpdate] = 0
	from [dw].[fact_Projekt_ÄTA] ÄTA

	union

	select distinct
		[FCProjectID] = ÄTAFactCDC.[FCProjectID]
		,[FCVersionID] = ÄTAFactCDC.[FCVersionID]
		,[KontoID] = ÄTAFactCDC.[KontoID]
		,[IncUpdate] = 1
	from [dw].[fact_Projekt_ÄTA_FactCDC] ÄTAFactCDC

	union

	select distinct
		[FCProjectID] = inköp.[FCProjectID]
		,[FCVersionID] = inköp.[FCVersionID]
		,[KontoID] = inköp.[KontoID]
		,[IncUpdate] = 0
	from [dw].[fact_Projekt_Inköp] inköp

	union

	select distinct
		[FCProjectID] = inköpFactCDC.[FCProjectID]
		,[FCVersionID] = inköpFactCDC.[FCVersionID]
		,[KontoID] = inköpFactCDC.[KontoID]
		,[IncUpdate] = 1
	from [dw].[fact_Projekt_Inköp_FactCDC] inköpFactCDC

	union 

	select distinct
		[FCProjectID] = ps.[FCProjectID]
		,[FCVersionID] = ps.[FCVersionID]
		,[KontoID] = ps.[KontoID]
		,[IncUpdate] = ps.[NrOfIncUpdateRows]
	from [dw].[fact_Projekt_Planning_Sum] ps
	where
		ABS(ps.[Kalkyl]) > 0.001

	union
	
	select distinct
		[FCProjectID] = inköp.[FCProjectID]
		,[FCVersionID] = inköp.[FCVersionID]
		,[KontoID] = inköp.[Property_KontoID]
		,[IncUpdate] = 0
	from [insikt].[FCObject_Inköp] inköp

		

) 
	select
		[FCProjectID] 
		,[FCVersionID] 
		,[KontoID] 
		,[IncUpdate] = SUM(IncUpdate)
		from Combos 
	group by
		[FCProjectID] 
		,[FCVersionID] 
		,[KontoID] 


GO
