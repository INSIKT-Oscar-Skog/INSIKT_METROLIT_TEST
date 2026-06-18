SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO












CREATE view [dw].[base_FCProject_FCProjectSource] as
-- Generate the view [dw].[base_FCProject_FCProjectSource_PropertyValues] with the procedure in app schema:
-- exec [app].[Support_Generate_FCProjectSource_PropertyValues] @INSIKT_SYS = 'INSIKT_METROLIT_SYS'
select
     FCProjectID = p.ID
    ,Code = p.Code
    ,Name = p.Name
    ,DisplayName = isnull(p.Name,'')
	,ProjektID = nullif(ppv.Projekt_60,-3)--nullif(ppv, -2) --select * from dw.base_Projekt
    ,StartDateID = try_cast(left(replace(ppv.[Byggstart datum_36], '-', ''), 8) as int)
    ,EndDateID = try_cast(left(replace(ppv.[Byggslut datum_38], '-', ''), 8) as int)
    ,StartMonthID = [app].[MonthID](try_cast(left(replace(ppv.[Byggstart datum_36], '-', ''), 8) as int))
    ,EndMonthID = [app].[MonthID](try_cast(left(replace(ppv.[Byggslut datum_38], '-', ''), 8) as int))
	,Timpris = CAST(ppv.[Timpris_77] as int)
    ,isDeleted = isnull(p.isDeleted,0)
	--,Projektledare = isnull(userProjektledare.FullName, '')
	,Projektstatus = isnull(predefinedProjektstatus.VisibleName,'')
    ,Kontraktsumma = isnull(ppv.[Kontraktssumma_45],0)
    ,InnehålletBelopp = isnull(ppv.[Innehållet belopp_63],0)
    ,TotaltInnehålletBelopp = isnull(ppv.[Totalt innehållet belopp_64],0)
    ,AnvändInnestående = 1e0
	,HuvudFCProjectID = p.ParentProjectID
-- select * 
from
    [INSIKT_METROLIT_SYS].dbo.FCProject p
	left join [dw].[base_FCProject_FCProjectSource_PropertyValues] ppv on
		ppv.FCProjectID = p.ID
	--left join [INSIKT_METROLIT_SYS].dbo.UserSecurityGroup userProjektledare on
	--	userProjektledare.UserID = ppv.Projektchef_27
	left join [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyPredefinedValue predefinedProjektstatus on
		predefinedProjektstatus.ID = ppv.Projektstatus_5
where
    p.FCTypeID = 2

GO
