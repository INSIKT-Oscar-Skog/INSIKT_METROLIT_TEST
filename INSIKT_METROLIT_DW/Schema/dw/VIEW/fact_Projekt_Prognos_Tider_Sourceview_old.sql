SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Projekt_Prognos_Tider_Sourceview_old] as
	select 
		[FCProjectID] = t.FCProjectID
	    ,[KontoID] = t.Property_KontoID
		,[DateID] = t.Property_DatumID
		,[Referensnyckel] = t.Property_Referensnyckel
		,[TBelopp] = t.Property_Summa
	from
		insikt.FCObject_Tider t
	where isnull(IsDeleted, 0) = 0


GO
