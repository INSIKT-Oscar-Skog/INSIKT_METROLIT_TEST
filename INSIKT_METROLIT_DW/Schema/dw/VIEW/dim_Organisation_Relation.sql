SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE view [dw].[dim_Organisation_Relation] as
select distinct
		[BolagID]
from
	dw.fact_GeneralLedger
--union select
--		[BolagID]
--from
--	dw.dim_Organisation_AdditionalRelation
union select
			[BolagID]
from
	dw.fact_Resultat_Planning

GO
