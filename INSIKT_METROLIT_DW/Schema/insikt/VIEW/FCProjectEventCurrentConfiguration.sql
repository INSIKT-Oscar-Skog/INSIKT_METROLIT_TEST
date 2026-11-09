SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [insikt].[FCProjectEventCurrentConfiguration] as
select
	rel.FCProjectEventID
	,EventName = e.Name
	,FCProjectPropertyID = rel.FCProjectPropertyID
	,FCProjectPropertyName = isnull(property.Name, 'Felaktig konfiguration - Projektegenskap finns ej')
	,FCProjectPropertyDisplayName = coalesce(property.DisplayName, property.Name,'Felaktig konfiguration - Projektegenskap finns ej')
	,FCTypeID = property.FCTypeID
	--select *
from
	insikt.FCProjectPropertyEventRelation rel
		inner join insikt.FCProjectEvent e on
			e.FCProjectEventID = rel.FCProjectEventID
		left join [INSIKT_METROLIT_SYS].dbo.FCProjectProperty property on
			property.ID = rel.FCProjectPropertyID

GO
