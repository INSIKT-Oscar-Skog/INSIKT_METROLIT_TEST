











CREATE view [insikt].[FCProjectPropertyValues_SourceView] as
 with mappning as (
	select fcprojectpropertyname = 'Anbud inämningsdatum', sourcecode = 'TM14' union all


	select 'Anbudsnummer', null union all
	select 'Affärsområde Anbud', null union all
	select 'Arbetschef anbud' , null union all
	select 'Kalkylator',null union all
	select 'Projektchef anbud',null union all
	--select 'Kund', null union all
	select 'Anbud startdatum', null union all
	select 'Anbud inlämningsdatum','TM14' union all
    select 'Anbudssuma', 'TM13' union all
	
	select 'Affärsområde', 'C1' union all
    select 'Arbetschef', 'C0' union all
    select 'ProjektChef', 'TM31' union all
    select 'Platschef', 'TM07' union all
    select 'Projektingenjör', 'TM08' union all
    select 'Arbetsledare', 'TM09' union all

	--select 'Adress för arbetsplatskontor ', null union all
	--select 'Postnr för arbetsplatskontor ', null union all
	--select 'Ort för arbetsplatskontor', null union all
	--select 'Leveransadress för byggarbetsplats', null union all
	--select 'Postnr för byggarbetsplats', null union all
	--select 'Ort för byggarbetsplats', null union all


	select 'Kundnummer', 'A4' union all
	select 'Kundnamn', 'A4' union all -- Vi låter kundnamn också gå på A4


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


	--select 'Attestant 1 - Rillion', 'TS11' union all
	--select 'Attestant 2 - Rillion', 'TS12' union all
	--select 'Attestant 3 - Rillion', 'TS13' union all
	--select 'Attestant Arbetschef - Rillion', 'TM28' union all
	--select 'Projektattestant för tid', 'TM29' union all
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
	FCProjectWithPropertyMappning as 
(
	select 
		FCProjectPropertyID = fcp.ID
		,FCProjectPropertyName = fcp.[Name]
		,FCProjectPropertyDataType = fcp.Datatype
		,SourcePropertyCode = m.sourcecode
		,HuvudprojektCode = case when proj.ParentCode is null then proj.Code else proj.ParentCode end -- Detta för att underprojekten ska ärva huvudprojektets egenskaper.
		,ProjectCode = proj.Code -- Här har vi alltså varje projekts Code. Projekt och huvudprojekt.
		,IsMultiSelect = isnull(fcp.isMultiselect,0)
	from mappning m 
	inner join INSIKT_METROLIT_SYS.dbo.FCProjectProperty fcp on
		fcp.[Name] = m.fcprojectpropertyname
	cross join [insikt].[FCProject_SourceView] proj
)
,
	SourceTableFromSA as
(
	select 
			SourceProjectCode = ar.attributeValue
			,SourcePropertyCode = ar.relatedAttributeId
			,SourcePropertyValue = ar.relationValue
			,SourcePropertyDescription = arv.[description]
			,rownum = ROW_NUMBER() over (partition by ar.attributeValue,ar.relatedAttributeID order by ar.relationDateFrom desc)
	from 
		[INSIKT_METROLIT_SA].[unit4].[AttributeRelations] ar
		left join INSIKT_METROLIT_SA.unit4.AttributeValues arv on -- vi måste left join för alla finns inte.
			arv.attributeId = ar.relatedAttributeId
			and arv.attributeValue = ar.relationValue
			and arv.companyId = '34'
	where 
		ar.attributeName = 'PROJEKT' 
		and ar.relationValueStatus = 'N' 
		and ar.companyId = '34'

)

select 
	FCProjectPropertyID			= fcpm.FCProjectPropertyID
	,ProjectCode				= fcpm.ProjectCode
	,SourcePropertyCode			= fcpm.SourcePropertyCode -- Onödig och gör det rörigt?
	--,ValueNumeric =  case when  fcpm.FCProjectPropertyDataType = 'numeric' and sourceTable.SourcePropertyDescription is null or
	--							(sourceTable.SourcePropertyDescription is not null and sourceTable.SourcePropertyCode in ('C0','TM07','TM08','TM31','A4'))
	--					  then try_cast(sourceTable.SourcePropertyValue as int) 
	--					  end
	,ValueNumeric =  case 
							when 
								fcpm.FCProjectPropertyDataType = 'numeric'
							then
								case 
									when 
										(sourceTable.SourcePropertyDescription is null
										 and sourceTable.SourcePropertyCode = 'TS08')
									then 
										try_cast(replace(sourceTable.SourcePropertyValue,' ','') as int)
									
									when 
										(sourceTable.SourcePropertyDescription is not null 
										and sourceTable.SourcePropertyCode in ('C0','TM07','TM08','TM31','A4'))
										then
											 try_cast(sourceTable.SourcePropertyValue as int)
								end
							end
	,ValueString = case when sourceTable.SourcePropertyDescription is null and fcpm.FCProjectPropertyDataType = 'string' then sourceTable.SourcePropertyValue
						when sourceTable.SourcePropertyDescription is not null and sourceTable.SourcePropertyCode not in ('C0','TM07','TM08','TM31','A4') then sourceTable.SourcePropertyDescription end
	,isMultiselect
--into #test -- drop table #test
from
	FCProjectWithPropertyMappning fcpm
	left join SourceTableFromSA sourceTable on 
		sourceTable.SourceProjectCode = fcpm.HuvudprojektCode -- joinar på huvuprojektcode så att vi nu gör att projekt ärver från huvudprojekt.
		and sourceTable.SourcePropertyCode = fcpm.SourcePropertyCode
where
	fcpm.IsMultiSelect = 0
	and sourceTable.rownum = 1 -- för att säkerställa att vi INTE får dubbla rader på sånt som inte är multiselect.
union all
select 
	FCProjectPropertyID			= fcpm.FCProjectPropertyID
	,ProjectCode				= fcpm.ProjectCode
	,SourcePropertyCode			= fcpm.SourcePropertyCode -- Onödig och gör det rörigt?
	--,ValueNumeric =  case when  fcpm.FCProjectPropertyDataType = 'numeric' and sourceTable.SourcePropertyDescription is null or
	--							(sourceTable.SourcePropertyDescription is not null and sourceTable.SourcePropertyCode in ('C0','TM09','TM07','TM08','TM31','A4'))
	--					  then try_cast(sourceTable.SourcePropertyValue as int) end
	,ValueNumeric =  case 
							when 
								fcpm.FCProjectPropertyDataType = 'numeric'
							then
								case 
									when 
										(sourceTable.SourcePropertyDescription is null
										 and sourceTable.SourcePropertyCode = 'TS08')
									then 
										try_cast(replace(sourceTable.SourcePropertyValue,' ','') as int) 
									
									when 
										(sourceTable.SourcePropertyDescription is not null 
										and sourceTable.SourcePropertyCode in ('C0','TM07','TM08','TM31','A4'))
										then
											 try_cast(sourceTable.SourcePropertyValue as int)
								end
							end
	,ValueString = case when sourceTable.SourcePropertyDescription is null and fcpm.FCProjectPropertyDataType = 'string' then sourceTable.SourcePropertyValue
						when sourceTable.SourcePropertyDescription is not null and sourceTable.SourcePropertyCode not in ('C0','TM09','TM07','TM08','TM31','A4') then sourceTable.SourcePropertyDescription end
	,isMultiselect
from
	FCProjectWithPropertyMappning fcpm
	left join SourceTableFromSA sourceTable on 
		sourceTable.SourceProjectCode = fcpm.HuvudprojektCode
		and sourceTable.SourcePropertyCode = fcpm.SourcePropertyCode
where
	fcpm.IsMultiSelect = 1



/*
select FCProjectPropertyID, ProjectCode, SourcePropertyCode, COUNT(*) from #searchDuplicates
where IsMultiSelect = 1
group by FCProjectPropertyID, ProjectCode, SourcePropertyCode
having COUNT(*) > 1

*/


