SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[fact_Projekt_Resultatsammanställning_Underlag_Utfall] as
	--select 
	--	[FCProjectID] = fcp.[FCProjectID]
	--	,[Amount] = sum(f.[Amount])
	--from
	--	[dw].[fact_Projekt_Utfall] f
	--	inner join [dw].[base_FCProject] fcp on 
	--		fcp.[ProjektID] = f.[ProjektID]
	--	inner join [dw].[base_Konto] k on
	--		k.[KontoID] = f.[KontoID]
	-- where
	-- 	k.[Code] BETWEEN 4000 AND 4999
	--group by 
	--	fcp.[FCProjectID]





	
WITH KombineradAmounts AS (
    SELECT 
        FCProjectID = fcp.[FCProjectID],
        Amount = SUM(f.[Amount])
    FROM
        [dw].[fact_Projekt_Utfall] f
        INNER JOIN [dw].[base_FCProject] fcp ON fcp.[ProjektID] = f.[ProjektID]
        INNER JOIN [dw].[base_Konto] k ON k.[KontoID] = f.[KontoID]
    WHERE
        k.[Code] BETWEEN 4000 AND 4999
    GROUP BY 
        fcp.[FCProjectID]

    UNION ALL

    SELECT 
        FCProjectID,
        Amount = SUM(TBelopp)
    FROM dw.fact_Projekt_Prognos_Tider
    GROUP BY FCProjectID
)
SELECT 
    FCProjectID,
    Amount = SUM(Amount)
FROM KombineradAmounts
GROUP BY FCProjectID


GO
