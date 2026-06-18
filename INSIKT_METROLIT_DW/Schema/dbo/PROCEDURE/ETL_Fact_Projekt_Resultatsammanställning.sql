SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [dbo].[ETL_Fact_Projekt_Resultatsammanställning]
(
    @Type nvarchar(4000) = null
    ,@ParamList nvarchar(4000) = null
    ,@ParentEventID int = null
    ,@FCProjectID int = null
    ,@FCVersionID int = null
)
as
----
---- Standardvariabler
----
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount

begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
            ,@EventObject = @ProcName
            ,@EventTitle = 'ETL_Fact_Projekt_Resultatsammanställning'
            ,@Description = 'Resultatsammanställning'

    declare @Incupdate int = app.CheckParamType(isnull(@Type, 'Full'), 'Incupdate')


    --declare @incupdate int = 0, @FCProjectID int = NULL
    --,@FCVersionID int = 1011


    drop table if exists #combo
	create table #Combo
	(
		[FCProjectID] int
		,[FCVersionID] int
		,primary key
		(
			[FCProjectID]
			,[FCVersionID]		
		)
	)

     ;with SourceCombos as
    (
        select
            [FCProjectID] = f.FCProjectID
            ,[FCVersionID] = f.FCVersionID
        from dw.fact_Projekt_Planning f
            inner join insikt.FCProject_Versions_CalcProcess calcprocess on
                calcprocess.FCProjectID = f.FCProjectID
                and calcprocess.FCVersionID = f.FCVersionID
        where
            calcprocess.[ProcessIsWriteEnabled] = 1
            and (@FCProjectID is null or calcprocess.FCProjectID = @FCProjectID)

        union

        select
            [FCProjectID] = f.FCProjectID
            ,[FCVersionID] = f.FCVersionID
        from dw.fact_Projekt_ÄTA f
            inner join insikt.FCProject_Versions_CalcProcess calcprocess on
                calcprocess.FCProjectID = f.FCProjectID
                and calcprocess.FCVersionID = f.FCVersionID
        where
            calcprocess.[ProcessIsWriteEnabled] = 1
            and (@FCProjectID is null or calcprocess.FCProjectID = @FCProjectID)

	),EventTrigger as
    (
    select distinct
        [FCProjectID] = triggerEvent.FCProjectID
        ,[FCVersionID] = triggerEvent.FCVersionID
    from dbo.FCProject_TriggerIncUpdateEvent_TriggerEvent_Resultatsammanställning triggerEvent
        inner join SourceCombos src on
            src.FCProjectID = triggerEvent.FCProjectID
            and src.FCVersionID = triggerEvent.FCVersionID
    ),
    IncUpdate as
	(

        select 
            [FCProjectID]
			,[FCVersionID]
        from dw.fact_Projekt_ÄTA_FactCDC

        union

        select 
            [FCProjectID]
			,[FCVersionID]
        from dw.fact_Projekt_Planning_Sum
        where NrOfIncUpdateRows > 0
    )


    insert into #Combo
    (
        [FCProjectID]
        ,[FCVersionID]
    )
    (
    select
        [FCProjectID] = f.FCProjectID
        ,[FCVersionID] = f.FCVersionID
    from
        SourceCombos f
    where
        @Incupdate = 0

    union
    select
        [FCProjectID] = et.FCProjectID
        ,[FCVersionID] = et.FCVersionID
    from EventTrigger et
    where
        @Incupdate = 1

    union
    select
        [FCProjectID] = inc.FCProjectID
        ,[FCVersionID] = inc.FCVersionID
    from IncUpdate inc
    where
        @Incupdate = 1
    )



    ;with Beräkningar as
    (
        select
            combo.FCProjectID
            ,combo.FCVersionID
            ,Kontraktsvärde   = isnull(fcp.Kontraktsumma, 0)
            ,AvtaladeÄTA      = isnull(äta.Amount, 0)
            ,PrognosKostnader = isnull(utfall.Amount, 0) + isnull(kalkyl.Amount, 0)
            ,Fakturerat       = isnull(fakturerat.Amount,0)
        from #Combo combo
            left join dw.base_FCProject fcp on
                fcp.FCProjectID = combo.FCProjectID
            left join dw.fact_Projekt_Resultatsammanställning_Underlag_ÄTA äta on
                äta.FCProjectID = combo.FCProjectID
                and äta.FCVersionID = combo.FCVersionID
            left join dw.fact_Projekt_Resultatsammanställning_Underlag_Utfall utfall on
                utfall.FCProjectID = combo.FCProjectID
            left join dw.fact_Projekt_Resultatsammanställning_Underlag_Kalkyl kalkyl on
                kalkyl.FCProjectID = combo.FCProjectID
                and kalkyl.FCVersionID = combo.FCVersionID
            left join dw.fact_Projekt_Resultatsammanställning_Underlag_Fakturerat fakturerat on
                fakturerat.FCProjectID = combo.FCProjectID
        group by
            combo.FCProjectID
            ,combo.FCVersionID
            ,fcp.Kontraktsumma
            ,äta.Amount
            ,fakturerat.Amount
            ,utfall.Amount
            ,kalkyl.Amount
    )
    
   -- drop table if exists #fact_Projekt_Resultatsammanställning
    select 
        FCProjectID
       ,FCVersionID
       ,ResultatsammanställningID = 1
       ,RSBelopp = Kontraktsvärde
       ,AuditTime = GETDATE()
       ,IncUpdate = 1
       ,ExistsInWriteTable = 0
       ,RowTypeID = 601
    into  #fact_Projekt_Resultatsammanställning
    from Beräkningar

    union all

    select
        FCProjectID
        ,FCVersionID
        ,ResultatsammanställningID = 2
        ,RSBelopp = AvtaladeÄTA
        ,AuditTime = GETDATE()
        ,IncUpdate = 1
        ,ExistsInWriteTable = 0
        ,RowTypeID = 601
    from Beräkningar

    union all

    select FCProjectID,
        FCVersionID
        ,ResultatsammanställningID = 7
        ,RSBelopp = PrognosKostnader
        ,AuditTime = GETDATE()
        ,IncUpdate = 1
        ,ExistsInWriteTable = 0
        ,RowTypeID = 601
    from Beräkningar


    union all

    select FCProjectID,
        FCVersionID
        ,ResultatsammanställningID = 15
        ,RSBelopp = Fakturerat
        ,AuditTime = GETDATE()
        ,IncUpdate = 1
        ,ExistsInWriteTable = 0
        ,RowTypeID = 601
    from Beräkningar


   -- select * from  #fact_Projekt_Resultatsammanställning
    --select * from [dw].[fact_Projekt_Resultatsammanställning]


    declare @TargetFilter nvarchar(4000) =
    'exists(
        select 1
        from #Combo src
        where
            src.FCProjectID = dw.fact_Projekt_Resultatsammanställning_sum.FCProjectID
            and src.FCVersionID = dw.fact_Projekt_Resultatsammanställning_sum.FCVersionID
    )'


    exec [app].[SyncTable]
    @SourceTable = '#fact_Projekt_Resultatsammanställning'
    ,@TargetTable = '[dw].[fact_Projekt_Resultatsammanställning_sum]'
    ,@JoinColumns = 'FCProjectID, FCVersionID, ResultatsammanställningID'
    ,@TargetFilter = @TargetFilter
    ,@DeleteMode = 3
    ,@SupressWarnings = 1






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
