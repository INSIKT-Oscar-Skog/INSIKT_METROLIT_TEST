SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






















CREATE view [insikt].[FCProject_SourcePropertiesValues] as

 with mappning as (
	select fcprojectpropertyname = 'Anbud inämningsdatum', sourcecode = 'TM14' union all


	select 'Anbudsnummer', null union all
	select 'Affärsområde Anbud', null union all
	select 'Arbetschef anbud' , null union all
	select 'Kalkylator',null union all
	select 'Projektchef anbud',null union all
	select 'Kund', null union all
	select 'Anbud startdatum', null union all
	select 'Anbud inlämningsdatum','TM14' union all
    select 'Anbudssumma', 'TM13' union all
	
	select 'Affärsområde', 'C1' union all
    select 'Arbetschef', 'C0' union all
    select 'ProjektChef', 'TM31' union all
    select 'Platschef', 'TM07' union all
    select 'Projektingenjör', 'TM08' union all
    select 'Arbetsledare', 'TM09' union all

	select 'Adress för arbetsplatskontor ', null union all
	select 'Postnr för arbetsplatskontor ', null union all
	select 'Ort för arbetsplatskontor', null union all
	select 'Leveransadress för byggarbetsplats', null union all
	select 'Postnr för byggarbetsplats', null union all
	select 'Ort för byggarbetsplats', null union all


	select 'Kundnummer', null union all
	select 'Kundnamn', null union all


    select 'Entreprenadsform', 'TM01' union all
    select 'Samverkan', 'TM10' union all
    select 'Byggstart datum', 'TM15' union all
    select 'Byggslut datum', 'TM16' union all

    select 'Slutbesiktning', 'TM17' union all
    select 'Garantibesiktning nr1 (2år)', 'TM18' union all
    select 'Garantibesiktning nr2 (5år)', 'TM19' union all
    select 'Datum överlämning till kund', 'TM20' union all
    select 'Datum överlämning eftermarknad', 'TM21' union all
    select 'Kallande till garantibesiktning', 'TM03' union all

    select 'Kontraktssumma', 'TS08' union all
    select 'Ersättningsform', 'TM06' union all


	select 'Attestant 1 - Rillion', 'TS11' union all
	select 'Attestant 2 - Rillion', 'TS12' union all
	select 'Attestant 3 - Rillion', 'TS13' union all
	select 'Attestant Arbetschef - Rillion', 'TM28' union all
	select 'Projektattestant för tid', 'TM29' union all
	select 'Uppdaterad', null union all


    select 'Anmälan till arbetsmiljöverket', 'TM02' union all
    select 'Anmälan till skatteverket', 'TM26' union all
    select 'PL-Nummer', 'TM27' union all
    select 'Ramavtal', 'TM11' union all
    select 'Ramavtalsnummer', 'TM12' union all

    select 'Kundtyp', 'TM05' union all
	select 'Projektkategori', 'TM25' union all
	select 'Projekttyp', 'B4' union all
    select 'Upphandlingsform', 'TM04' union all
	select 'Projektstatus','ZP05'
)
,

	mapToFCProjectProperty as 
(
	select 
		FCProjectPropertyID = fcp.ID
		,FCProjectPropertyName = fcp.[Name]
		,FCProjectPropertyDataType = fcp.Datatype
		,SourceCode = m.sourcecode
		,fcp.isMultiselect
	from mappning m 
	inner join [INSIKT_METROLIT_SYS].dbo.FCProjectProperty fcp on
		fcp.[Name] = m.fcprojectpropertyname
)

,

	projects as -- denna finns för att kunna göra så att underprojekt ärver projektegenskaperna från huvudprojektet. Vi borde kunna ta base_FCProject istället då den nu har "huvudprojektid"
(
	--- Vi kan nog ta bort den här och gå mot fcproject_sourceview istället. 
	select
		Code = hp.Code
		,ProjektID = null -- huvudprojekt ska inte ha projektid i projektegenskapen "projekt"
		,ParentCode = hp.Code -- Huvudprojekt har ingen parent såklart, men för att få till logiken i sista selecten så har jag satt "parentCode" = "code"
	from
		dw.base_HuvudProjekt hp
	where 
		hp.IsDeleted = 0 and hp.Code is not null
	union all
	select
		Code = up.Code
		,ProjektID = up.ProjektID
		,ParentCode = hpp.Code
	from
		dw.base_projekt up
		inner join dw.base_HuvudProjekt hpp on -- joina på dw.base_projekt som är huvudprojekt för att sätta parentcode.
			hpp.HuvudProjektID = up.HuvudprojektID
	where
		up.IsDeleted = 0 and up.Code is not null
)
,

	attributeRelationsWithRowNum as -- lagt till den här för att vi fick flera arbetschefer(C0) på projekt
(
		select 
			*
			,rownum = ROW_NUMBER() over (partition by ar.attributeValue,ar.relatedAttributeID order by ar.relationDateFrom desc)
		from [INSIKT_METROLIT_SA].[unit4].[AttributeRelations] ar
		where ar.attributeName = 'PROJEKT' and ar.relationValueStatus = 'N' and companyId = 'TM'

)
select 
	FCProjectPropertyID			= mfcp.FCProjectPropertyID
	,FCProjectPropertyName		= mfcp.FCProjectPropertyName
	,FCProjectPropertyDataType	= mfcp.FCProjectPropertyDataType
	,ProjectCode				= p.Code
	,SourcePropertyCode			= mfcp.SourceCode -- Onödig och gör det rörigt?
	,SourceHuvudProjectCode		= ar.attributeValue
	,ProjektID					= p.ProjektID
	,sourceProjectPropertyValue = ar.relationValue
	,ValueNumeric =  case when  mfcp.FCProjectPropertyDataType = 'numeric' and arv.[description] is null or
								(arv.[description] is not null and ar.relatedAttributeId in ('C0','TM07','TM08','TM31'))
						  then ar.relationValue end
	,ValueString = case when arv.[description] is null and mfcp.FCProjectPropertyDataType = 'string' then ar.relationValue
						when arv.[description] is not null and ar.relatedAttributeId not in ('C0','TM07','TM08','TM31') then arv.[description] end
	,isMultiselect
--into #test -- drop table #test

--select *
from
	projects p --mapToFCProjectProperty mfcp
	cross join mapToFCProjectProperty mfcp 
	left join attributeRelationsWithRowNum ar on
			mfcp.SourceCode = ar.relatedAttributeId
			and p.ParentCode = ar.attributeValue
			and ar.rownum = 1
	--inner join [INSIKT_METROLIT_SA].[unit4].[AttributeRelations] ar on -- Innan jag la till attributeRelationsWithRowNum
	--		mfcp.SourceCode = ar.relatedAttributeId
	left join [INSIKT_METROLIT_SA].unit4.AttributeValues arv on -- vi måste left join för alla finns inte.
			arv.attributeId = ar.relatedAttributeId
			and arv.attributeValue = ar.relationValue
			and arv.companyId = 'TM'
	--where arv.companyId = 'TM'
	--left join mapToFCProjectProperty mfcp
	--inner join projects p on
	--		p.ParentCode = ar.attributeValue
	--




--where
--	ar.attributeName = 'PROJEKT' and ar.relationValueStatus = 'N' -- innan jag la till attributeRelationsWithRowNum

  /*

  with projectPropSourceCodes as
  (
	 select distinct
	ProjektEgenskap = ar.relatedAttributeName
	,ProjektEgenskapeSourceCode = ar.relatedAttributeId
  from 
 [INSIKT_METROLIT_SA].[unit4].[AttributeRelations] ar
	where 
		(
			ar.relatedAttributeId in (
		'TM14', 'TM13', 'C1', 'C0', 'TM31', 'TM07', 'TM08', 'TM09',
		'TM01', 'TM10', 'TM15', 'TM16', 'TM17', 'TM18', 'TM19', 'TM20',
		'TM21', 'TM03', 'TS08', 'TM02', 'TM26', 'TM27', 'TM11', 'TM12',
		'TM05', 'TM25', 'B4', 'TM04'
									)
		)

  )
  ,
	mapFCProjectToSource as
 (
	select
	ProjektEgenskapSourceName = fc.ProjektEgenskap
	,ProjektEgenskapSourceCode = fc.ProjektEgenskapeSourceCode
	,FCProjectPropertyID = fcp.ID
	,FCProjectPropertyDesc = fcp.Description
	,FCProjectPropertyDisplayName = fcp.[Name]
	,FCProjectPropertyDataType = fcp.Datatype
	from
		projectPropSourceCodes fc
		inner join [INSIKT_METROLIT_SYS].dbo.FCProjectProperty fcp on
			fcp.Description = fc.ProjektEgenskapeSourceCode

 )
 select
	mfc.*
	,ProjektID = p.ProjektID
	,SourcePropertyValue = ar.relationValue
 from mapFCProjectToSource mfc
 inner join [INSIKT_METROLIT_SA].[unit4].[AttributeRelations] ar on 
		mfc.ProjektEgenskapSourceCode = ar.relatedAttributeId
		and ar.attributeName = 'PROJEKT'
inner join dw.base_Projekt p on
		p.Code = ar.attributeValue
	



	*/

GO
