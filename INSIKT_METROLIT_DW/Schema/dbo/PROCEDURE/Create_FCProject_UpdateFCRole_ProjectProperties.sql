SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [dbo].[Create_FCProject_UpdateFCRole_ProjectProperties]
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
			,@EventTitle = 'ETL Dolda egenskap FCRole'
			,@Description = ''

			select 
				[FrånStommen] = f.ID
				,[FCRole] = 
						case when f.ID = 16
							then 119
							when f.ID = 22
							then 118
							when f.ID = 26
							then 114
							when f.ID = 27
							then 115
							when f.ID = 29
							then 117
							when f.ID = 37
							then 116
							else null
						end
			into #Mappning
			-- select *
			from [INSIKT_METROLIT_SYS].dbo.fcprojectproperty f
			where id in (16,22,26,27,29,37)

			

			select distinct
				[ProjectID] = ppv.[ProjectID]
				,[ProjectPropertyID] = f.[FCRole]
				,[ValueNumeric] = usg.[UserID]
				,[ValueString] = null
				,[FCProjectPropertyPredefinedValueID] = null
				,[ProjectPropertyGroupInstanceID] = null
				,[ModifiedBy] = -1
				,[ModifiedDate] = GETUTCDATE()
			into #FCProjectPropertyValue_Update
			from #Mappning f
				left join [INSIKT_METROLIT_SYS].[dbo].[FCProjectProperty] pp on
					pp.[ID] = f.[FrånStommen]
				left join [INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue] ppv
					on ppv.[ProjectPropertyID] = pp.[ID]
				left join [dw].[base_Anställd] anst on
					anst.[AnställdID] = ppv.[ValueNumeric]
				inner join [INSIKT_METROLIT_SYS].[dbo].[UserSecurityGroup] usg on
					usg.[FullName] = anst.[DisplayName]

		
			
    exec [app].[SyncTable]
        @SourceTable = '#FCProjectPropertyValue_Update'
        ,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
        ,@JoinColumns = 'ProjectID, ProjectPropertyID, ValueNumeric'
        ,@DeleteMode = 3 --insert/update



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
