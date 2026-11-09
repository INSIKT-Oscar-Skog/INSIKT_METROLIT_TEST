SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO











/*
	Vy för att hantera behörighetsstyrning i projektanalysen.
	Vyn tar ut behörigheter baserat på TaskID = 10 (Show all projects), 
	kopplingar i projektkorten och koppla användare och organisation
*/

CREATE view [dw].[fact_SecurityMemberAccess_Projektanalys_INSIKTProjekt_SourceView] as 

With UsersWithShowAllFCProjects as
(
	--Manuella användare
    select distinct
        [UserID] = usg.[UserID]
        ,[UserName] = usg.[UserName]
    from [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRoleRelation] usgrRel
        inner join [INSIKT_METROLIT_SYS].[dbo].[RoleTaskRelation] rtRel on 
            rtRel.[RoleID] = usgrRel.[RoleID]
        inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroup] usg on 
            usg.[UserID] = usgrRel.[UserID]
        inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRelation] usgRel on 
            usgRel.[UserID] = usg.[UserID]
    where
        rtRel.[TaskID] = 10
        and usgRel.[SecurityGroupID] not in (5) --App_Insikt_Admin
       -- and usgRel.[SecurityGroupID] not in (select [SecurityGroupID] from SecurityGroupAffärsområdeMap) --Exkludera ledningsgrupper

    union
    
	--Fullt synkroniserad baserat på säkerhetsgrupp
    select distinct
        [UserID] = usg.[UserID]
        ,[UserName] = usg.[UserName]
    from [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRoleRelation] usgrRel
        inner join [INSIKT_METROLIT_SYS].[dbo].[RoleTaskRelation] rtRel on 
            rtRel.[RoleID] = usgrRel.[RoleID]
        inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRelation] usgRel on 
            usgRel.[SecurityGroupID] = usgrRel.[UserID]
        inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroup] usg on 
            usg.[UserID] = usgRel.[UserID]
    where
        rtRel.[TaskID] = 10
        and usgRel.[SecurityGroupID] not in (5) --App_Insikt_Admin
      --  and usgRel.[SecurityGroupID] not in (select [SecurityGroupID] from SecurityGroupAffärsområdeMap) --Exkludera ledningsgrupper
)
--TaskID = 10 (Show all projects)
select
    [UserID] = showAllFCProjects.[UserID]
    ,[UserName] = showAllFCProjects.[UserName]
    ,[FCProjectID] = fcp.[FCProjectID]
    ,[HasINSIKTProjektAccess] = 1
from [dw].[base_FCProject] fcp
    cross join UsersWithShowAllFCProjects showAllFCProjects
where
    --fcp.HuvudFCProjectID is not null
     ISNULL(fcp.[IsDeleted], 0) = 0

union

--Kopplingar i projektkort
select distinct
    [UserID] = usg.[UserID]
    ,[UserName] = usg.[UserName]
    ,[FCProjectID] = fcp.[FCProjectID]
    ,[HasINSIKTProjektAccess] = 1
from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] fcpv
    inner join [dw].[base_FCProject] fcp on 
        fcp.[FCProjectID] = fcpv.[ProjectID]
    inner join [INSIKT_METROLIT_SYS].[dbo].[FCProjectProperty] fcpp on 
        fcpp.[ID] = fcpv.[ProjectPropertyID]
    inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroup] usg on 
            usg.[UserID] = fcpv.[ValueNumeric] 
    inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRelation] usgRel on 
            usgRel.[UserID] = usg.[UserID] 
where
    --fcp.HuvudFCProjectID is not null
     fcpp.[ID] in (114,115,116,117,118,119,61)
    and fcpp.[isUser] = 1
    and usg.[SuperAdmin] is null
    and usgRel.[SecurityGroupID] not in (5) --App_Insikt_Admin
  --  and usgRel.[SecurityGroupID] not in (select [SecurityGroupID] from SecurityGroupAffärsområdeMap) --Exkludera ledningsgrupper
    and ISNULL(fcp.[IsDeleted], 0) = 0

union 

--Koppla användare och organisation
select distinct
    [UserID] = usg.[UserID]
	,[UserName] = usg.[UserName]
    ,[FCProjectID] = fcp.[FCProjectID]
    ,[HasINSIKTProjektAccess] = 1
from [INSIKT_METROLIT_SYS].[dbo].[FCProjectUserRelation] fcProjectRel
	inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroup] usg on 
		usg.[UserID] = fcProjectRel.[UserID]
    inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroupRelation] usgRel on 
            usgRel.[UserID] = usg.[UserID] 
	left join [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] fpv on 
		fpv.[ProjectPropertyID] = fcProjectRel.[FCProjectPropertyID]
		and 
        (
            fpv.[FCProjectPropertyPredefinedValueID] = fcProjectRel.[FCProjectPropertyPredefinedValueID]
            or fpv.[ValueNumeric] = fcProjectRel.[ValueNumeric]
            or fpv.[ValueString] = fcProjectRel.[ValueString]
        )
	inner join [dw].[base_FCProject] fcp on 
		fcp.[FCProjectID] = ISNULL(fpv.[ProjectID], fcProjectRel.[FCProjectID])
		or fcProjectRel.[AllProjects] = 1
 --where
   -- fcp.HuvudFCProjectID is not null
    --and usgRel.[SecurityGroupID] not in (select [SecurityGroupID] from SecurityGroupAffärsområdeMap) --Exkludera ledningsgrupper




GO
