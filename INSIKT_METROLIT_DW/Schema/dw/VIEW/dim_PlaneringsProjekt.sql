SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dw].[dim_PlaneringsProjekt] AS
	SELECT 
		FCProjectID = p.ID 
		,Name = p.Name
		,Code = p.Code
		,StartDate = ppv3.ValueString
		,EndDate = ppv4.ValueString
		,StartFiscalPeriodID = isnull(ppv3Time.FiscalPeriodID,202501)
		,EndFiscalPeriodID = isnull(ppv4Time.FiscalPeriodID,203512)
		,ProjektTyp = ppvTyp.FCProjectPropertyPredefinedValueID
	FROM 
	 [INSIKT_METROLIT_SYS].dbo.FCProject p 
			left join [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue ppv3 on
				ppv3.ProjectID = p.id
				and ppv3.ProjectPropertyID = 3
			left join dw.dim_Time ppv3Time on
				ppv3time.date = ppv3.ValueString
			left join [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue ppv4 on
				ppv4.ProjectID = p.id
				and ppv4.ProjectPropertyID = 4
			left join dw.dim_Time ppv4Time on
				ppv4time.date = ppv4.ValueString
			left join  [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue ppvTyp on
				ppvTyp.ProjectID = p.id
				and ppvtyp.ProjectPropertyID = 6
				
	WHERE 
		FCTypeID = 2

GO
