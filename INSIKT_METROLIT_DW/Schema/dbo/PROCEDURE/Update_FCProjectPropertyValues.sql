SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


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
	    ,[ModifiedBy] = -1
	    ,[ModifiedDate] = GETUTCDATE()
		,[IsMultiselect] = fcpv.isMultiselect
	  into #FCProject_PropertyValues
	  -- select * 
	  from [dw].[base_FCProject] fcp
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
	    ,[ModifiedBy] = -1
	    ,[ModifiedDate] = GETUTCDATE()
		,[IsMultiselect] = 0
	  -- select * 
	  from 
	  	[dw].[base_FCProject] fcp
	    inner join insikt.FCProjectProperty_Adresser_Sourceview fcpv on 
	        fcpv.[ProjectCode] = fcp.Code
	
	
	-- temp tabell för att hämta ut antal rader för de som har multiselect. 
		select
			fcp.ProjectID
			,fcp.ProjectPropertyID
		into #multiselectPropertiesWithCount
		from
			#FCProject_PropertyValues fcp
		where fcp.IsMultiselect = 1
		
	
		-- Sync för alla projektegenskaper som inte är multiselect samt de projektegenskaper som har multiselect men endast 1 rad.
		select
			[ProjectID] 
			,[ProjectPropertyID] 
			,[ValueNumeric] 
			,[ValueString] 
			,[ModifiedBy] 
			,[ModifiedDate]
		into #FCProject_PropertyValues_Sync
		from
			#FCProject_PropertyValues f
		where f.IsMultiselect = 0

		-- select * from #FCProject_PropertyValues_Sync

		-- Kolla dubbletter på nyckeln (ProjectID, ProjectPropertyID)
		-- select
		-- 	ProjectID,
		-- 	ProjectPropertyID,
		-- 	Antal = count(*)
		-- from #FCProject_PropertyValues_Sync
		-- group by
		-- 	ProjectID,
		-- 	ProjectPropertyID
		-- having count(*) > 1


		exec [app].[SyncTable]
			@SourceTable = '#FCProject_PropertyValues_Sync'
			,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
			,@JoinColumns = 'ProjectID, ProjectPropertyID'
			,@DeleteMode = 3 --Insert/Update
		

		select
			[ProjectID] = f.ProjectID
			,[ProjectPropertyID] = f.ProjectPropertyID
			,[ValueNumeric]  = f.ValueNumeric
			,[ValueString]   = f.ValueString
			,[ModifiedBy]    = f.ModifiedBy
			,[ModifiedDate]  = f.ModifiedDate
		into #multiselectProperties
		from
			#FCProject_PropertyValues f
			inner join #multiselectPropertiesWithCount m on
				m.ProjectID = f.ProjectID
				and m.ProjectPropertyID = f.ProjectPropertyID

		-- select * from #multiselectProperties


		select distinct
			mp.ProjectID, 
			mp.ProjectPropertyID
		into #insertDeleteProperties
		from
			#multiselectProperties mp
			left join [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue fcpvaluenumeric on
				fcpvaluenumeric.ProjectID = mp.ProjectID
				and fcpvaluenumeric.ProjectPropertyID = mp.ProjectPropertyID
				and fcpvaluenumeric.ValueNumeric = mp.ValueNumeric
			left join [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue fcpvaluestring on
				fcpvaluestring.ProjectID = mp.ProjectID
				and fcpvaluestring.ProjectPropertyID = mp.ProjectPropertyID
				and fcpvaluestring.ValueString = mp.ValueString
		where
			fcpvaluenumeric.ID is null
			or
			fcpvaluestring.ID is null
		
		-- select * from #insertDeleteProperties

		
		

	
		if exists (select 1 from #insertDeleteProperties)
		begin
			-- det här blir deleten
			delete fcpv
			from [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue fcpv
			inner join #insertDeleteProperties i on
				i.ProjectID = fcpv.ProjectID
				and i.ProjectPropertyID = fcpv.ProjectPropertyID
	
			insert into [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] (
				[ProjectID]
			    ,[ProjectPropertyID]
			    ,[ValueNumeric]
			    ,[ValueString]
			    ,[FCProjectPropertyPredefinedValueID]
			    ,[ProjectPropertyGroupInstanceID]
			    ,[ModifiedBy]
			    ,[ModifiedDate]
			)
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






GO
