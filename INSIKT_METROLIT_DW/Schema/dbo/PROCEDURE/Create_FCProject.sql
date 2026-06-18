SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[Create_FCProject] 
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
          ,@EventTitle = 'Create FCProject'
          ,@Description = ''



    --Huvudprojekt
	-- huvudprojekt behöver inte ha med projektid då det inte är relevant. kan tas bort från mergen också. 

    select
         [Code] = fcpSrc.[Code]
        ,[Name] = fcpSrc.[Name]
        ,[Notes] = fcpSrc.[Notes]
        ,[ModifiedBy] = null
        ,[ModifiedDate] = null
        ,[CreatedBy] = -1
        ,[CreatedDate] = GETUTCDATE()
        ,[isDeleted] = fcpSrc.[isDeleted]
        ,[SortOrder] = fcpSrc.[SortOrder]
        ,[isLocked] = fcpSrc.[isLocked]
        ,[FCTypeID] = fcpSrc.[FCTypeID]
        ,[CompanyID] = fcpSrc.[CompanyID]
        ,[ParentProjectID] = null 
        ,[ProjektID] = fcpSrc.[ProjektID]
        --,[ParentCode] = fcpSrc.ParentCode 
    into #FCProject_Huvudprojekt

	-- select * 
    from [insikt].[FCProject_SourceView] fcpSrc 
		left join [dw].[base_FCProject] fcp on -- vi joinar på code nu då huvudprojekt INTE har ett projektid i sourceview.
            fcp.[Code] = fcpSrc.[Code]
    where
        fcpSrc.[ParentCode] is null
		and fcp.FCProjectID is null


    create clustered index IX_FCProject_Huvudprojekt on #FCProject_Huvudprojekt
    (
        [Code]
    )

	create table #InsertedParentProjects
	(
		[FCProjectID] int
		--,[ProjektID] int
	)
	merge into [INSIKT_METROLIT_SYS].[dbo].[FCProject] as target
	using #FCProject_Huvudprojekt as source
	on 1 = 0
	when not matched then 
		insert ([Code], [Name], [Notes], [ModifiedBy], [ModifiedDate], [CreatedBy], [CreatedDate], [isDeleted], [SortOrder], [isLocked], [FCTypeID], [CompanyID], [ParentProjectID])
		values ([Code], [Name], [Notes], [ModifiedBy], [ModifiedDate], [CreatedBy], [CreatedDate], [isDeleted], [SortOrder], [isLocked], [FCTypeID], [CompanyID], [ParentProjectID])
	output
		inserted.[ID] as FCProjectID
		--,source.[ProjektID] as ProjektID 
	into #InsertedParentProjects ([FCProjectID]); --, [ProjektID]);



	--Synca in Projekt projektegenskaper för nya huvudprojekt
	-- Vi behöver inte den här då huvudprojekt inte ska ha något projektid i projektegenskapen "projekt", men vi kanske vill synca in affärsområde nu direkt istället?
    select
        [ProjectID] = fcp.[FCProjectID]
        ,[ProjectPropertyID] = 62 --IsHuvudProjekt, 
        ,[ValueNumeric] = 1
        ,[ValueString] = null
        ,[FCProjectPropertyPredefinedValueID] = null
        ,[ModifiedBy] = -1
        ,[ModifiedDate] = GETUTCDATE()
    into #FCProjectPropertyValues_Huvudprojekt
    from #InsertedParentProjects fcp
	
	
	exec [app].[SyncTable]
        @SourceTable = '#FCProjectPropertyValues_Huvudprojekt'
        ,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
        ,@JoinColumns = 'ProjectID, ProjectPropertyID'
        ,@DeleteMode = 3 --Insert/Update 
	--

	 --Ladda dw.base_FCProject med nya huvudprojekt
    exec [dbo].[ETL_DimensionPart_FCProject]



   --Delprojekt

    select
        [Code] = fcpSrc.[Code]
        ,[Name] = fcpSrc.[Name]
        ,[Notes] = fcpSrc.[Notes]
        ,[ModifiedBy] = null
        ,[ModifiedDate] = null
        ,[CreatedBy] = -1
        ,[CreatedDate] = GETUTCDATE()
        ,[isDeleted] = fcpSrc.[isDeleted]
        ,[SortOrder] = fcpSrc.[SortOrder]
        ,[isLocked] = fcpSrc.[isLocked]
        ,[FCTypeID] = fcpSrc.[FCTypeID]
        ,[CompanyID] = fcpSrc.[CompanyID]
        ,[ParentProjectID] = fcpParent.[FCProjectID]
        ,[ProjektID] = fcpSrc.[ProjektID]
    into #FCProject_Underprojekt
	-- select * 
    from [insikt].[FCProject_SourceView] fcpSrc
		left join [dw].[base_FCProject] fcp on
            fcp.[Code] = fcpSrc.[Code]
		inner join dw.base_FCProject fcpParent on -- borde kunna köra inner join? jag kommer ju inte ifrån dubbeljoin eftersom ett underprojekt inte finns i base_FCProject vid init.
			fcpParent.Code = fcpSrc.ParentCode
    where
        fcpSrc.[ParentCode] is not null
		and fcp.FCProjectID is null

		
		


    create clustered index IX_FCProject_Delprojekt on #FCProject_Underprojekt
    (
        [Code]
    )

	create table #InsertedFCProjects
	(
		[FCProjectID] int
		,[ProjektID] int
	)
	merge into [INSIKT_METROLIT_SYS].[dbo].[FCProject] as target
	using #FCProject_Underprojekt as source
	on 1 = 0
	when not matched then 
		insert ([Code], [Name], [Notes], [ModifiedBy], [ModifiedDate], [CreatedBy], [CreatedDate], [isDeleted], [SortOrder], [isLocked], [FCTypeID], [CompanyID], [ParentProjectID])
		values ([Code], [Name], [Notes], [ModifiedBy], [ModifiedDate], [CreatedBy], [CreatedDate], [isDeleted], [SortOrder], [isLocked], [FCTypeID], [CompanyID], [ParentProjectID])
	output
		inserted.[ID] as FCProjectID
		,source.[ProjektID] as ProjektID 
	into #InsertedFCProjects ([FCProjectID], [ProjektID]);

    --Synca in ProjektID för projektegenskap "projekt" för nya underprojekt
    select
        [ProjectID] = fcp.[FCProjectID]
        ,[ProjectPropertyID] = 60 --Projekt
        ,[ValueNumeric] = fcp.[ProjektID]
        ,[ValueString] = null
        ,[FCProjectPropertyPredefinedValueID] = null
        ,[ModifiedBy] = -1
        ,[ModifiedDate] = GETUTCDATE()
    into #FCProjectPropertyValues_Underprojekt
    from #InsertedFCProjects fcp
	union all
	 select
        [ProjectID] = fcp.[FCProjectID]
        ,[ProjectPropertyID] = 62 --Projekt
        ,[ValueNumeric] = 0
        ,[ValueString] = null
        ,[FCProjectPropertyPredefinedValueID] = null
        ,[ModifiedBy] = -1
        ,[ModifiedDate] = GETUTCDATE()
    from #InsertedFCProjects fcp



    exec [app].[SyncTable]
        @SourceTable = '#FCProjectPropertyValues_Underprojekt'
        ,@TargetTable = '[INSIKT_METROLIT_SYS].[dbo].[FCProjectPropertyValue]'
        ,@JoinColumns = 'ProjectID, ProjectPropertyID'
        ,@DeleteMode = 3 


	--Ladda base_FCProject med nya projekt
    exec [dbo].[ETL_DimensionPart_FCProject]

	--  declare @DynXMLA nvarchar(max)
	-- set @DynXMLA = 
	-- 	'<Batch xmlns="http://schemas.microsoft.com/analysisservices/2003/engine">
	-- 		<ErrorConfiguration xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100">
	-- 			<KeyDuplicate>IgnoreError</KeyDuplicate>
	-- 		</ErrorConfiguration>
	-- 	  <Process xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100" xmlns:ddl200="http://schemas.microsoft.com/analysisservices/2010/engine/200" xmlns:ddl200_200="http://schemas.microsoft.com/analysisservices/2010/engine/200/200">
	-- 		<Object>
	-- 			<DatabaseID>INSIKT_METROLIT_Projekt</DatabaseID>
	-- 			<DimensionID>Projektplanering</DimensionID>
	-- 		</Object>
	-- 		<Type>ProcessAdd</Type>
	-- 		<WriteBackTableCreation>UseExisting</WriteBackTableCreation>
	-- 	  </Process>
	-- 	</Batch>'
	-- --print @DynXMLA
	-- exec (@DynXMLA) at [INSIKT_METROLIT_AS]


	

	-- vi kör en between då vi har >= och <= i caset.
	-- dvs vi inkluderar från och med och till och med.
	declare @VersionAbleToStart int = 
	(
				select 
					FCVersionID = min(p.FCVersionID) -- Kan tas bort sen när ett intervall är bestämt.
					-- select * 
				from 
					insikt.ProjectCalcVersionAbleToStart p
				where
					app.GetDateID(GETDATE()) between p.OpenFromDateID and p.OpenToDateID 
	)

	set @VersionAbleToStart = 1007 -- hårdkodat nu så vi hamnar på p10.
	

	/*
		Tagit bort parentproject i insertedFCProjectCalcProcess.
		Huvudprojekt behöver inte ha någon kalkylversion!

		  --select
    --    [FCProjectID] = [FCProjectID]
    --    ,[FCVersionID] = @VersionAbleToStart --Förkalkyl
    --    ,[CurrentStepID] = null
    --    ,[CreatedDate] = GETUTCDATE() --Används utc av INSIKT?
    --    ,[CreatedBy] = -1
    --    ,[ModifiedDate] = null
    --    ,[ModifiedBy] = null
    --    ,[LastGeneratedTransactionID] = 0
    --from #InsertedParentProjects
	--
  



	*/
	



	-- Kalkyl

	create table #InsertedFCProjectCalcProcess
    (
        [ID] int primary key
    )
    --Skapa upp förkalkyl för nyskapade projekt
    insert into [INSIKT_METROLIT_SYS].[dbo].[FCProjectCalcProcess]
    (
        [FCProjectID]
        ,[FCVersionID]
        ,[CurrentStepID]
        ,[CreatedDate]
        ,[CreatedBy]
        ,[ModifiedDate]
        ,[ModifiedBy]
        ,[LastGeneratedTransactionID]
    )
    output inserted.[ID] into #InsertedFCProjectCalcProcess --
	select
        [FCProjectID] = [FCProjectID]
        ,[FCVersionID] = @VersionAbleToStart --Förkalkyl
        ,[CurrentStepID] = null
        ,[CreatedDate] = GETUTCDATE() --Används utc av INSIKT?
        ,[CreatedBy] = -1
        ,[ModifiedDate] = null
        ,[ModifiedBy] = null
        ,[LastGeneratedTransactionID] = 0
    from #InsertedParentProjects
	union all
    select
        [FCProjectID] = [FCProjectID]
        ,[FCVersionID] = @VersionAbleToStart --Förkalkyl
        ,[CurrentStepID] = null
        ,[CreatedDate] = GETUTCDATE() --Används utc av INSIKT?
        ,[CreatedBy] = -1
        ,[ModifiedDate] = null
        ,[ModifiedBy] = null
        ,[LastGeneratedTransactionID] = 0
    from #InsertedFCProjects

    insert into [INSIKT_METROLIT_SYS].[dbo].[FCProjectCalcStep]
    (
        [FCProjectCalcStepTypeID]
        ,[FCProjectCalcProcessID]
        ,[Order]
        ,[FinishedDate]
        ,[FinishedBy]
		--,[IsFinished]
    )
    select 
        [FCProjectCalcStepTypeID] = 1
        ,[FCProjectCalcProcessID] = [ID]
        ,[Order] = 1
        ,[FinishedDate] = null
        ,[FinishedBy] = null
		--,[IsFinished] = 0
    from #InsertedFCProjectCalcProcess



	--Uppdatera vilket steg vi är på i förkalkylen
    update calcProcess
    set [CurrentStepID] = calcStep.[ID]
    from [INSIKT_METROLIT_SYS].[dbo].[FCProjectCalcProcess] calcProcess
        inner join #InsertedFCProjectCalcProcess insCalcProcess on 
            insCalcProcess.[ID] = calcProcess.[ID]
        inner join [INSIKT_METROLIT_SYS].[dbo].[FCProjectCalcStep] calcStep on
            calcStep.[FCProjectCalcProcessID] = calcProcess.[ID]
    where
        calcStep.[Order] = 1

    --Kör dimsync
   exec [INSIKT_METROLIT_SYS].[dbo].[Support_RunDimensionSynchronizer]

    --Läs in utfall för de ny skapade projekten
    insert into [dbo].[FCProject_TriggerIncUpdateEvent]
    (
        [FCProjectID]
        ,[ProcessAdd_Utfall]
    )
    select 
        [FCProjectID]
        ,[ProcessAdd_Utfall] = 1
    from #InsertedParentProjects
    union all
    select 
        [FCProjectID]
        ,[ProcessAdd_Utfall] = 1
    from #InsertedFCProjects

	/*
	Nedan procedure för att sätta korrekta UserID i dolda projektegenskaper
	*/

	exec [dbo].[Create_FCProject_UpdateFCRole_ProjectProperties]

	-- exec [dbo].[Update_FCProjectPropertyValues] för att sätta alla andra properties?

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
