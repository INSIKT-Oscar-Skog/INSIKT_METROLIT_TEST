




CREATE PROCEDURE [dbo].[Update_FCProjectPropertyValues] 
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
)
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount

begin try

	--------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
          ,@EventTitle = 'Update FCProject ProjectPropertyValues'
          ,@Description = ''

-- select * from dw.base_Projekt where projektid = 559 
    --Hämta ut projektegenskaper och synca in dessa mot FCProject
 /*
  select
    [ProjectID] = fcp.[FCProjectID]
    ,[ProjectPropertyID] = fcpv.[FCProjectPropertyID]
    ,[ValueNumeric] = fcpv.[ValueNumeric]
    ,[ValueString] = fcpv.[ValueString]
    --,[FCProjectPropertyPredefinedValueID] = null
    ,[ModifiedBy] = -1
    ,[ModifiedDate] = GETUTCDATE()
  into #FCProject_PropertyValues
  -- select * 
  from [dw].[base_FCProject] fcp
  -- select * 
    inner join [insikt].[FCProject_SourcePropertiesValues] fcpv on 
        fcpv.[ProjectCode] = fcp.Code --SUBSTRING(fcp.[Code],charindex(':',fcp.[Code]) + 1,len(fcp.[Code]))
  where fcpv.isMultiselect = 0

  exec [app].[SyncTable]
      @SourceTable = '#FCProject_PropertyValues'
      ,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
      ,@JoinColumns = 'ProjectID, ProjectPropertyID'
      ,@DeleteMode = 3 --Insert/Update 
	  */

	drop table if exists #multiselectProperties
	drop table if exists #FCProject_PropertyValues
	drop table if exists #multiselectPropertiesWithCount
	drop table if exists #FCProject_PropertyValues_Sync


	-- hämta ut alla projektegenskaper
	select
	    [ProjectID] = fcp.[FCProjectID]
	    ,[ProjectPropertyID] = fcpv.[FCProjectPropertyID]
	    ,[ValueNumeric] = case when fcpv.FCProjectPropertyID in (22,26,27,29,37) then ISNULL(a.AnställdID,-14) else fcpv.ValueNumeric end
	    ,[ValueString] = fcpv.[ValueString]
	    --,[FCProjectPropertyPredefinedValueID] = null
	    ,[ModifiedBy] = -1
	    ,[ModifiedDate] = GETUTCDATE()
		,[IsMultiselect] = fcpv.isMultiselect
	  into #FCProject_PropertyValues
	  -- select * 
	  from [dw].[base_FCProject] fcp
	  -- select * 
	    inner join [insikt].[FCProjectPropertyValues_SourceView] fcpv on 
	        fcpv.[ProjectCode] = fcp.Code
		left join dw.base_Anställd a on
				a.Code = fcpv.ValueNumeric
				and fcpv.FCProjectPropertyID in (22,26,27,29,37)
	  union all
	  select
	    [ProjectID] = fcp.[FCProjectID]
	    ,[ProjectPropertyID] = afcpv.[FCProjectPropertyID]
	    ,[ValueNumeric] = ISNULL(a.AnställdID,-14)
	    ,[ValueString] = afcpv.[ValueString]
	    --,[FCProjectPropertyPredefinedValueID] = null
	    ,[ModifiedBy] = -1
	    ,[ModifiedDate] = GETUTCDATE()
	    ,[IsMultiselect] = 0
	  -- select * 
	  from [dw].[base_FCProject] fcp
	  -- select * 
	    inner join insikt.FCProject_Attestanter_Sourceview afcpv on 
	        afcpv.[ProjectCode] = fcp.Code
		inner join dw.base_Anställd a on
	  		a.Code = afcpv.ValueNumeric
	  union all
	  select
	    [ProjectID] = fcp.[FCProjectID]
	    ,[ProjectPropertyID] = fcpv.[FCProjectPropertyID]
	    ,[ValueNumeric] = fcpv.ValueNumeric
	    ,[ValueString] = fcpv.[ValueString]
	    --,[FCProjectPropertyPredefinedValueID] = null
	    ,[ModifiedBy] = -1
	    ,[ModifiedDate] = GETUTCDATE()
		,[IsMultiselect] = 0
	  -- select * 
	  from [dw].[base_FCProject] fcp
	  -- select * 
	    inner join insikt.FCProjectProperty_Adresser_Sourceview fcpv on 
	        fcpv.[ProjectCode] = fcp.Code
		
		-- vet inte vad det här är. Någon som felsökt? Kommenterar ut just nu bc\triandori
	--select ROW_NUMBER() over (partition by projectid, projectpropertyid order by projectid) as apa, *
	--into #Apatemp
	--from #FCProject_PropertyValues 
	--
	--delete #Apatemp where apa > 1
	--
	--select
	--	[ProjectID] 
	--    ,[ProjectPropertyID]
	--    ,[ValueNumeric]  
	--    ,[ValueString] 
	--    --,[FCProjectPrope
	--    ,[ModifiedBy] 
	--    ,[ModifiedDate] 
	--into #Temp2
	--from #Apatemp
	
	
	
	-- temp tabell för att hämta ut antal rader för de som har multiselect. 
		select
			fcp.ProjectID
			,fcp.ProjectPropertyID
			,nrOfRows = COUNT(*)
		into #multiselectPropertiesWithCount
		from
			#FCProject_PropertyValues fcp
		where fcp.IsMultiselect = 1
		group by fcp.[ProjectID],fcp.[ProjectPropertyID]
		
	
	-- Sync för alla projektegenskaper som inte är multiselect samt de projektegenskaper som har multiselect men endast 1 rad.
		select
			[ProjectID] 
			,[ProjectPropertyID] 
			,[ValueNumeric] 
			,[ValueString] 
			--,[FCProjectPropertyPredefinedValueID] = null
			,[ModifiedBy] 
			,[ModifiedDate]
		into #FCProject_PropertyValues_Sync
		from
			#FCProject_PropertyValues f
		where f.IsMultiselect = 0
		union all
		select
			[ProjectID] = f.ProjectID
			,[ProjectPropertyID] = f.ProjectPropertyID
			,[ValueNumeric]  = f.ValueNumeric
			,[ValueString]   = f.ValueString
			--,[FCProjectPropertyPredefinedValueID] = null
			,[ModifiedBy]    = f.ModifiedBy
			,[ModifiedDate]  = f.ModifiedDate
		from
			#FCProject_PropertyValues f
			inner join #multiselectPropertiesWithCount m on
					m.ProjectID = f.ProjectID
					and m.ProjectPropertyID = f.ProjectPropertyID
					and m.nrOfRows = 1

	
			
		--select ProjectID, ProjectPropertyID, COUNT(*) from #FCProject_PropertyValues_Sync
		--group by ProjectID,ProjectPropertyID
		--having COUNT(*) > 1


-- select projectid, projectpropertyid from #FCProject_PropertyValues_Sync
-- group by projectid, projectpropertyid
-- having COUNT(*) > 1
-- select * from dw.base_FCProject where fcprojectid = 559 or projektid = 397
--
-- av anledningar får vi duplikat på detta projekt så vi tar bort det nu som hotfix...måste kolla VARFÖR
-- Vi vet anledningen nu. Det gäller 641 också. Vi kör den här hotfixen tills vi rensar.
		

		exec [app].[SyncTable]
		 @SourceTable = '#FCProject_PropertyValues_Sync'
		,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
		,@JoinColumns = 'ProjectID, ProjectPropertyID'
		,@DeleteMode = 3 --Insert/Update
		
	    --select COUNT(*) from [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]
		-- Insert delete för multiselect = 1 och fler än 1 rad.
	
		select
			[ProjectID] = f.ProjectID
			,[ProjectPropertyID] = f.ProjectPropertyID
			,[ValueNumeric]  = f.ValueNumeric
			,[ValueString]   = f.ValueString
			--,[FCProjectPropertyPredefinedValueID] = null
			,[ModifiedBy]    = f.ModifiedBy
			,[ModifiedDate]  = f.ModifiedDate
		into #multiselectProperties
		from
			#FCProject_PropertyValues f
			inner join #multiselectPropertiesWithCount m on
					m.ProjectID = f.ProjectID
					and m.ProjectPropertyID = f.ProjectPropertyID
					and m.nrOfRows > 1
	
		-- kolla om det finns någon förändring mot det som ligger i sys.
		select distinct
			mp.ProjectID, 
			mp.ProjectPropertyID
		into #insertDeleteProperties
		from
			#multiselectProperties mp
			left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue fcpvaluenumeric on
					fcpvaluenumeric.ProjectID = mp.ProjectID
					and fcpvaluenumeric.ProjectPropertyID = mp.ProjectPropertyID
					and fcpvaluenumeric.ValueNumeric = mp.ValueNumeric
			left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue fcpvaluestring on
					fcpvaluestring.ProjectID = mp.ProjectID
					and fcpvaluestring.ProjectPropertyID = mp.ProjectPropertyID
					and fcpvaluestring.ValueString = mp.ValueString
			--left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue fcppredefinedvalues on
			--		fcppredefinedvalues.ProjectID = mp.ProjectID
			--		and fcppredefinedvalues.ProjectPropertyID = mp.ProjectPropertyID
			--		and fcppredefinedvalues.FCProjectPropertyPredefinedValueID = mp.FCProjectPropertyPredefinedValueID
		where
			fcpvaluenumeric.ID is null
			or
			fcpvaluestring.ID is null
			--or
			--fcppredefinedvalues.ID is null
		
		
	
		 if exists (select 1 from #insertDeleteProperties)
			 begin
			      -- det här blir deleten
				 delete fcpv
				 from INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue fcpv
				 inner join #insertDeleteProperties i on
						i.ProjectID = fcpv.ProjectID
						and i.ProjectPropertyID = fcpv.ProjectPropertyID
		
				insert into [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]
				           ([ProjectID]
				           ,[ProjectPropertyID]
				           ,[ValueNumeric]
				           ,[ValueString]
				           ,[FCProjectPropertyPredefinedValueID]
				           ,[ProjectPropertyGroupInstanceID]
				           ,[ModifiedBy]
				           ,[ModifiedDate])
						select
							[ProjectID] = fcv.ProjectID
				           ,[ProjectPropertyID] = fcv.ProjectPropertyID
				           ,[ValueNumeric]
				           ,[ValueString]
				           ,[FCProjectPropertyPredefinedValueID] = null
				           ,[ProjectPropertyGroupInstanceID] = null
				           ,[ModifiedBy]
				           ,[ModifiedDate]
						from
							#FCProject_PropertyValues fcv
							inner join #insertDeleteProperties i on
								i.ProjectID = fcv.ProjectID
								and i.ProjectPropertyID = fcv.ProjectPropertyID
	
		     end



  --  declare @DynXMLA nvarchar(max)
		--set @DynXMLA = 
  --    '<Batch xmlns="http://schemas.microsoft.com/analysisservices/2003/engine">
		--  <Parallel>
		--    <Process xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100" xmlns:ddl200="http://schemas.microsoft.com/analysisservices/2010/engine/200" xmlns:ddl200_200="http://schemas.microsoft.com/analysisservices/2010/engine/200/200" xmlns:ddl300="http://schemas.microsoft.com/analysisservices/2011/engine/300" xmlns:ddl300_300="http://schemas.microsoft.com/analysisservices/2011/engine/300/300" xmlns:ddl400="http://schemas.microsoft.com/analysisservices/2012/engine/400" xmlns:ddl400_400="http://schemas.microsoft.com/analysisservices/2012/engine/400/400" xmlns:ddl500="http://schemas.microsoft.com/analysisservices/2013/engine/500" xmlns:ddl500_500="http://schemas.microsoft.com/analysisservices/2013/engine/500/500">
		--      <Object>
		--        <DatabaseID>INSIKT_METROLIT_Projekt</DatabaseID>
		--        <DimensionID>Projektplanering</DimensionID>
		--      </Object>
		--      <Type>ProcessUpdate</Type>
		--      <WriteBackTableCreation>UseExisting</WriteBackTableCreation>
		--    </Process>
		--  </Parallel>
		--</Batch>'
		----print @DynXMLA
		--exec (@DynXMLA) at [INSIKT_METROLIT_AS]

    --Ladda base_FCProject med nya/uppdaterade projektegenskaper
    exec [dbo].[ETL_DimensionPart_FCProject] 
    
	exec app.LogEventStop @EventIDStack = @EventIDStack out
    --------------------------------------------------------------------------
    -- Stop
    --------------------------------------------------------------------------
end try
begin catch
    --
    -- Roll back any transactions and log errors
    --
    if @TranCount = 0 and @@trancount > 0 rollback tran
    exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
    exec app.ReThrowError
end catch



