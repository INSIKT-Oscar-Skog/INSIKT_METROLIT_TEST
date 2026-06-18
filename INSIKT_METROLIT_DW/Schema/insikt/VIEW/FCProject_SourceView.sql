SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO















CREATE view [insikt].[FCProject_SourceView] as

select
	ProjektID = null
	,Code = huvudProjekt.Code
	,[Name] = huvudProjekt.[Name]
    ,[Notes] = null 
    ,[isDeleted] = 0 
    ,[SortOrder] = null
    ,[isLocked] = 0 
    ,[FCTypeID] = 2 
    ,[CompanyID] = 1
	,[ParentCode] = null
	,ParentProjectID = null
	-- select *
from
	dw.base_HuvudProjekt huvudProjekt
	where huvudProjekt.IsDeleted = 0 and huvudProjekt.Code is not null
union all
select
	ProjektID = projekt.ProjektID
	,Code = projekt.Code
	,[Name] = projekt.[Name]
    ,[Notes] = null 
    ,[isDeleted] = 0
    ,[SortOrder] = null
    ,[isLocked] = 0 
    ,[FCTypeID] = 2 
    ,[CompanyID] = 1
	,[ParentCode] = huvudProjekt.Code
	,ParentProjectID = huvudProjekt.HuvudProjektID
	-- select * 
from
	dw.base_Projekt projekt
	inner join dw.base_HuvudProjekt huvudProjekt on
		huvudProjekt.HuvudProjektID = projekt.HuvudprojektID
	where projekt.IsDeleted = 0 and projekt.Code is not null





GO
