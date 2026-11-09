SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [insikt].[FCProject_CopyProject]
(
    @Type nvarchar(4000) = null
    ,@ParamList nvarchar(4000) = null
    ,@ParentEventID int = null
    ,@FCProjectID int
    ,@UserID int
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
    -- exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
    --         ,@EventObject = @ProcName
    --         ,@EventTitle = 'FCProject_CopyProject'
    --         ,@Description = 'Kopierar projekt'
    --
    declare @FCProjectName nvarchar(max)
            ,@FCProjectNameNew nvarchar(max)
            ,@FCProjectIDNew int
            ,@FCVersionID int
            ,@FCProjectCalcStepID int
            ,@FCProjectCalcProcessID int

    declare @ExcludedProjectPropertyIDs table (ID int)
    insert into @ExcludedProjectPropertyIDs (ID)
    values 
        (55) -- SA_Projektnummer
    
    exec dbo.ETL_DimensionPart_FCProject
    set @FCProjectName = (select DisplayName from dw.base_FCProject where FCProjectID = @FCProjectID)

    print @FCProjectName
    --
    -- Exempel på anrop till annan procedur. Observera @ParentEventID = @EventIDStack
    --
    -- --
    -- -- ETL_Procedur
    -- --
    -- 	exec dbo.[ETL_Procedur]
    -- 		@Type = @Type
    -- 		,@ParamList = @ParamList
    -- 		,@ParentEventID	= @EventIDStack

    select * from [INSIKT_METROLIT_SYS].dbo.FCProject p where p.ID = @FCProjectID
    
    -- Vi läser ut denna från inserted.id, men vi vill sätta in ID i namnet på kopian för att identifiera den.
    set @FCProjectIDNew = (select max(ID) + 1 from [INSIKT_METROLIT_SYS].dbo.FCProject)

    declare @FCProjectNew table (ID int, Name nvarchar(max))
    insert into [INSIKT_METROLIT_SYS].dbo.FCProject
    (
        [Code]
        ,[Name]
        ,[Notes]
        ,[ModifiedBy]
        ,[ModifiedDate]
        ,[CreatedBy]
        ,[CreatedDate]
        ,[isDeleted]
        ,[SortOrder]
        ,[isLocked]
        ,[FCTypeID]
        ,[CompanyID]
        ,[ParentProjectID]
    )
    output inserted.ID, inserted.Name into @FCProjectNew
    select
        --Code KAN vara null, så nedan hantering löser att den förblir null om den är det.
        [Code] = [p].[Code] + ':' + cast(@FCProjectIDNew as nvarchar(10))
        ,[Name] = concat([p].[Name], ' (Kopia ID: ', @FCProjectIDNew, ')')
        ,[p].[Notes]
        ,[ModifiedBy] = null
        ,[ModifiedDate] = null
        ,[CreatedBy] = @UserID
        ,[CreatedDate] = getutcdate()
        ,[p].[isDeleted]
        ,[p].[SortOrder]
        ,[p].[isLocked]
        ,[p].[FCTypeID]
        ,[p].[CompanyID]
        ,[p].[ParentProjectID]
    from
        [INSIKT_METROLIT_SYS].dbo.FCProject p
    where p.ID = @FCProjectID
    select
        @FCProjectIDNew = ID 
        ,@FCProjectNameNew = Name
    from @FCProjectNew

    -- select pp.ID, pp.Name,ppv.* 
    insert into [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue
    (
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
        [ProjectID] = fpn.ID,
        [ppv].[ProjectPropertyID],
        [ppv].[ValueNumeric],
        [ppv].[ValueString],
        [ppv].[FCProjectPropertyPredefinedValueID],
        [ppv].[ProjectPropertyGroupInstanceID],
        [ppv].[ModifiedBy],
        [ppv].[ModifiedDate]
    -- into #FCProjectProperties
    from [INSIKT_METROLIT_SYS].dbo.FCProjectPropertyValue ppv 
        inner join [INSIKT_METROLIT_SYS].dbo.FCProjectProperty pp on pp.ID = ppv.ProjectPropertyID
        cross join @FCProjectNew fpn
        left join @ExcludedProjectPropertyIDs epp on epp.ID = pp.ID
    where 
        ppv.ProjectID = @FCProjectID
        and pp.isProjectCode = 0
        and pp.isProjectName = 0
        and epp.ID is null



    select
        -- top 1
        -- fcp.*
        -- ,fcs.*
        -- fcp.FCProjectID
        FCProjectID = @FCProjectIDNew
        ,fcp.FCVersionID
        ,fcp.CreatedDate
        ,fcs.FCProjectCalcStepTypeID
        ,fcs.[Order]
        ,fcsur.UserID
        ,VersionOrder = dense_rank() over (partition by fcp.FCProjectID order by fcp.CreatedDate)
    into #FCProjectCalcProcessSteps
    from
        [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess fcp
        inner join [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStep fcs on fcs.FCProjectCalcProcessID = fcp.ID
        inner join [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStepUserRelation fcsur on fcsur.FCProjectCalcStepID = fcs.ID
    where fcp.FCProjectID = @FCProjectID
    order by
            fcp.CreatedDate

    select * from #FCProjectCalcProcessSteps
    -- select [ID],
    -- [FCProjectID],
    -- [FCVersionID],
    -- [CurrentStepID],
    -- [CreatedDate],
    -- [CreatedBy],
    -- [ModifiedDate],
    -- [ModifiedBy],
    -- [LastGeneratedTransactionID] 
    -- from [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess

    declare @FCProjectCalcProcess table (ID int, FCProjectID int, FCVersionID int)

    insert into [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess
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
    output inserted.ID, inserted.FCProjectID, inserted.FCVersionID into @FCProjectCalcProcess
    select top 1
        [FCProjectID] = fcp.FCProjectID
        ,[FCVersionID] = fcp.FCVersionID
        ,[CurrentStepID] = null
        ,[CreatedDate] = getutcdate()
        ,[CreatedBy] = @UserID
        ,[ModifiedDate] = null
        ,[ModifiedBy] = null
        ,[LastGeneratedTransactionID] = 0
    from
        #FCProjectCalcProcessSteps fcp
    where
        fcp.VersionOrder = 1

    select * from @FCProjectCalcProcess
    

    -- select
    --     [ID]
    --     ,[FCProjectCalcStepTypeID]
    --     ,[FCProjectCalcProcessID]
    --     ,[Order]
    --     ,[FinishedDate]
    --     ,[FinishedBy]
    --     ,[IsFinished]
    -- from
    --     [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStep 

    declare @FCProjectCalcStep table  (
        ID int
        ,FCProjectCalcStepTypeID int
        ,FCProjectCalcProcessID int
        ,[Order] int
    )
    insert into [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStep
    (
        [FCProjectCalcStepTypeID]
        ,[FCProjectCalcProcessID]
        ,[Order]
        ,[FinishedDate]
        ,[FinishedBy]
    )
    output inserted.ID, inserted.FCProjectCalcStepTypeID, inserted.FCProjectCalcProcessID, inserted.[Order] into @FCProjectCalcStep
    select
        distinct
        [FCProjectCalcStepTypeID] = fcp.FCProjectCalcStepTypeID
        ,[FCProjectCalcProcessID] = fcp_inserted.ID
        ,[Order] = fcp.[Order]
        ,[FinishedDate] = null
        ,[FinishedBy] = null
        -- ,[fcp].[FCVersionID]
        -- -- ,[fcp].[CreatedDate]
        -- ,[fcp].[FCProjectCalcStepTypeID]
        -- -- ,[fcp].[UserID]
        -- -- ,[fcp].[VersionOrder]
    from
        #FCProjectCalcProcessSteps fcp
        inner join @FCProjectCalcProcess fcp_inserted on 
            fcp_inserted.FCVersionID = fcp.FCVersionID
            and fcp_inserted.FCProjectID = fcp.FCProjectID
    where
        fcp.VersionOrder = 1

    select * from @FCProjectCalcStep
    insert into [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStepUserRelation
    (
        [FCProjectCalcStepID]
        ,[UserID]
    )
    select distinct
        [fcs].ID,
        [fcp].[UserID]
    from
        -- [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStepUserRelation fcsur
        @FCProjectCalcStep fcs
        inner join #FCProjectCalcProcessSteps fcp on
            fcs.FCProjectCalcStepTypeID = fcs.FCProjectCalcStepTypeID
            and fcs.[Order] = fcp.[Order]
    update fcp
    set 
        fcp.CurrentStepID = fcs.ID
    from
        [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess fcp
        inner join @FCProjectCalcProcess fcp_inserted on
            fcp_inserted.ID = fcp.ID
        inner join @FCProjectCalcStep fcs on
            fcs.FCProjectCalcProcessID = fcp.ID
            and fcs.[Order] = 1
    declare @logDescription nvarchar(4000) = (select concat('Kopierar projekt ' , @FCProjectName , ' (ID: ' , cast(@FCProjectID as nvarchar(10)) , ') till ' , @FCProjectNameNew , ' (ID: ' , cast(@FCProjectIDNew as nvarchar(10)) , ')'))
    print (@logDescription)

	declare @DynXMLA nvarchar(max)
	set @DynXMLA = 
		'<Batch xmlns="http://schemas.microsoft.com/analysisservices/2003/engine">
			<ErrorConfiguration xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100">
				<KeyDuplicate>IgnoreError</KeyDuplicate>
			</ErrorConfiguration>
		  <Process xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100" xmlns:ddl200="http://schemas.microsoft.com/analysisservices/2010/engine/200" xmlns:ddl200_200="http://schemas.microsoft.com/analysisservices/2010/engine/200/200">
			<Object>
				<DatabaseID>INSIKT_METROLIT_Projekt</DatabaseID>
				<DimensionID>Projektplanering</DimensionID>
			</Object>
			<Type>ProcessAdd</Type>
			<WriteBackTableCreation>UseExisting</WriteBackTableCreation>
		  </Process>
		</Batch>'
	--print @DynXMLA
	exec (@DynXMLA) at [INSIKT_METROLIT_AS]

	exec [dbo].[ETL_DimensionPart_FCProject]

    exec [INSIKT_METROLIT_SYS].dbo.Support_RunDimensionSynchronizer @FCTypeID = 2

    -- waitfor delay '00:00:15'
    -- exec app.LogEventStop @EventIDStack = @EventIDStack out
    --------------------------------------------------------------------------
end try
begin catch
    --
    -- Rulla tillbaka eventualla transaktioner startade i den här procedurn och logga fel.
    --
    if @TranCount = 0 and @@trancount > 0 rollback tran
    exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
    exec app.ReThrowError
end catch  

GO
