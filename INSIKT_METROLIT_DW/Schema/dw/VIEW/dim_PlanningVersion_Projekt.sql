SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dw].[dim_PlanningVersion_Projekt] AS
select 
        FCVersionID = v.ID
        ,Name = v.Name
		,[PeriodMonth] = v.[PeriodMonth]
		,[PreviousBudgetID] = v.[PreviousBudgetID]
    from
        [INSIKT_METROLIT_SYS].[dbo].[FCVersion] v
    where
        v.FCVersionCategoryID in (0, 1, 2,5) -- vi ska bara ha 5 senare.

/*
vet inte varför man har gjort nedanstående för. Ovanstående är ny för att få med föregående version. bc\triandori
	SELECT 
		v.ID as FCVersionID,
		v.Name as Name
	FROM [INSIKT_METROLIT_SYS].dbo.FCVersion v
	inner join [INSIKT_METROLIT_SYS].dbo.FCVersionFCTypeRelation rel
	on (rel.FCTypeID = 2 and rel.FCVersionID = v.ID)
*/


GO
