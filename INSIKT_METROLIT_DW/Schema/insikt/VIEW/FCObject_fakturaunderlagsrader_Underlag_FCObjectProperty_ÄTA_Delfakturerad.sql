







CREATE view [insikt].[FCObject_fakturaunderlagsrader_Underlag_FCObjectProperty_ÄTA_Delfakturerad] as

select distinct
	[FCObjectID_Parent] = äta.FCObjectID
	,[VisibleName] = äta.Property_Namn
	-- select * 
from
	[insikt].[FCObject_ÄTA] äta
where
	äta.Property_Ekonomistatus = 8
	and isnull(äta.IsDeleted,0) = 0

