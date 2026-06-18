SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_Fact_Projekt_Periodisering_Calc]
(
    @Type nvarchar(4000) = null
    ,@ParamList nvarchar(4000) = null
    ,@ParentEventID int = null
    ,@FCProjectID int = null
	,@FCVersionID int = null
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
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
            ,@EventObject = @ProcName
            ,@EventTitle = 'ETL_Fact_Project_Periodisering_Calc'
            ,@Description = 'Räknar om periodisering'

	declare @Incupdate int = app.CheckParamType(isnull(@Type, 'Full'), 'Incupdate')

    create table #Combo 
    (
        [FCProjectID] int
        ,[FCVersionID] int
        ,[KontoID] int
        ,primary key
        (
            [FCProjectID]
            ,[FCVersionID]
            ,[KontoID]
        )
    )

    ;with 
    Combos as
    (
        select
            [FCProjectID] = f.FCProjectID
            ,[FCVersionID] = f.FCVersionID
            ,[KontoID] = f.KontoID
        from
            dw.fact_Projekt_Periodisering_Planning_Underlag_Kalkyl f
            inner join insikt.FCProject_Versions_CalcProcess calcprocess on 
                calcprocess.FCProjectID = f.FCProjectID
                and calcprocess.FCVersionID = f.FCVersionID
        where
            calcprocess.[ProcessIsWriteEnabled] = 1
        union
        select
            [FCProjectID] = f.FCProjectID
            ,[FCVersionID] = f.FCVersionID
            ,[KontoID] = f.KontoID
        from
            dw.fact_Projekt_Utfall_Fryst f
            inner join insikt.FCProject_Versions_CalcProcess calcprocess on 
                calcprocess.FCProjectID = f.FCProjectID
                and calcprocess.FCVersionID = f.FCVersionID
        where
            calcprocess.[ProcessIsWriteEnabled] = 1
    )
    ,EventTrigger as
    (
        select
            [FCProjectID] = triggerEvent.FCProjectID
            ,[FCVersionID] = triggerEvent.FCVersionID
            ,[KontoID] = triggerKombination.KontoID
        from dbo.FCProject_TriggerIncUpdateEvent_ProcessAdd_Periodisering triggerEvent
            inner join Combos triggerKombination on
                triggerKombination.FCProjectID = triggerEvent.FCProjectID
                and triggerKombination.FCVersionID = triggerEvent.FCVersionID
        where
            @Incupdate = 1
    )
    ,IncUpdate as 
    (
        select
            [FCProjectID] = kalkyl.FCProjectID
            ,[FCVersionID] = kalkyl.FCVersionID
            ,[KontoID] = kalkyl.KontoID
        from dw.fact_Projekt_Periodisering_Planning_Underlag_Kalkyl kalkyl
        where
            kalkyl.[NrOfIncUpdateRows] > 0

        union 
        select
            [FCProjectID] = periodisering.FCProjectID
            ,[FCVersionID] = periodisering.FCVersionID
            ,[KontoID] = periodisering.KontoID
        from dw.fact_Projekt_Periodisering_Planning_Underlag_Periodisering periodisering
        where
            periodisering.NrOfIncUpdateRows > 0

        union
        select
            [FCProjectID] = manuella.FCProjectID
            ,[FCVersionID] = manuella.FCVersionID
            ,[KontoID] = manuella.KontoID
        from dw.fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader manuella
        where
            manuella.[NrOfIncUpdateRows] > 0

        union
        select
            [FCProjectID] = metod.FCProjectID
            ,[FCVersionID] = metod.FCVersionID
            ,[KontoID] = metod.KontoID
        from dw.fact_Projekt_Periodisering_Planning_Underlag_Metod metod
        where
            metod.[NrOfIncUpdateRows] > 0

        union
        select
            [FCProjectID] = f.FCProjectID
            ,[FCVersionID] = f.FCVersionID
            ,[KontoID] = f.KontoID
        from
            dw.fact_Projekt_Utfall_Fryst_FactCDC f
    )
    -- declare @IncUpdate int = 0
    insert into #Combo
    (
        [FCProjectID]
        ,[FCVersionID]
        ,[KontoID]
    )
    select
        [FCProjectID] = f.FCProjectID
        ,[FCVersionID] = f.FCVersionID
        ,[KontoID] = f.KontoID
    from
        Combos f
    where
        @Incupdate = 0

    union
    select
        [FCProjectID] = et.FCProjectID
        ,[FCVersionID] = et.FCVersionID
        ,[KontoID] = et.KontoID
    from EventTrigger et
    where
        @Incupdate = 1

    union
    select
        [FCProjectID] = inc.FCProjectID
        ,[FCVersionID] = inc.FCVersionID
        ,[KontoID] = inc.KontoID
    from IncUpdate inc
    where
        @Incupdate = 1

    select
		[FCProjectID] = combo.FCProjectID
		,[FCVersionID] = combo.FCVersionID
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
        ,[KontoID] = combo.KontoID
        -- Om periodiseringsmetod är manuell ska rest vara 0 för att kunna räkna bort periodisering
        ,[Rest] = iif(metod.PeriodiseringsMetod = 'ManuellEjAktiveradHeltUrSpel', 0, isnull(kalkyl.Kalkyl, 0) - isnull(periodisering.PeriodiseratBelopp, 0) - isnull(utfall.Amount,0))
        ,[AntalManuellaMånader] = isnull(periodisering.AntalManuellaMånader, 0) --  Om variabeln för exkludering är satt undantas månader med manuell periodisering
        ,[StartMonthID] =
        (
            select max(MonthID)
            from
                (
                values
                    (fcp.StartMonthID) -- Projektets startmånad
                    ,(app.MonthID(app.DateAddMonth(utilities.LastUtfallMonthID * 100 + 1, 1))) -- Senaste utfallsmånaden + 1
                    ,(utilities.FCProjectStartWritabilityMonthID) --Innevarande månad
                    ,(metod.StartMonthID) -- Metodens startmånad
                ) as m (MonthID)
        )
        ,EndMonthID =
        (
            select min(MonthID)
            from
                (
                values
                    (fcp.EndMonthID) -- Projektets slutmånad
                    ,(nullif(metod.EndMonthID, 0)) -- Metodens slutmånad
                ) as m (MonthID)
        )
    into #periodiseringsunderlag
	from #Combo combo
        inner join dw.base_FCProject fcp on 
            fcp.FCProjectID = combo.FCProjectID
        inner join dw.fact_Projekt_Utilities utilities on
            utilities.FCProjectID = combo.FCProjectID
            and utilities.FCVersionID = combo.FCVersionID
        left join dw.fact_Projekt_Periodisering_Planning_Underlag_Kalkyl kalkyl on 
            kalkyl.FCProjectID = combo.FCProjectID
            and kalkyl.FCVersionID = combo.FCVersionID
             -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
            and kalkyl.KontoID = combo.KontoID
		left join dw.fact_Projekt_Periodisering_Planning_Underlag_Utfall utfall on
			utfall.FCProjectID = kalkyl.FCProjectID
            and utfall.FCVersionID = kalkyl.FCVersionID
            -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
            and utfall.KontoID = kalkyl.KontoID
        left join dw.fact_Projekt_Periodisering_Planning_Underlag_Periodisering periodisering on
            periodisering.FCProjectID = kalkyl.FCProjectID
            and periodisering.FCVersionID = kalkyl.FCVersionID
            -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
            and periodisering.KontoID = kalkyl.KontoID
        left join dw.fact_Projekt_Periodisering_Planning_Underlag_Metod metod on
            metod.FCProjectID = kalkyl.FCProjectID
            and metod.FCVersionID = kalkyl.FCVersionID
            -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
            and metod.KontoID = kalkyl.KontoID

    -- Ta bort rader där start eller end month är null (dvs ej giltiga för periodisering)
    delete from #periodiseringsunderlag
    where nullif(EndMonthID, 0) is null or nullif(StartMonthID, 0) is null

    -- Beräknad kolumn för nrofmonths
    alter table #periodiseringsunderlag
    add NrOfMonths as (datediff(month,
                                convert(datetime,convert(char(8),nullif(StartMonthID*100+1, 0)), 112),
                                convert(datetime,convert(char(8),nullif(EndMonthID*100+1, 0)), 112)
                                ) + 1 - AntalManuellaMånader)

    select
        [FCProjectID] = f.FCProjectID
        ,[FCVersionID] = f.FCVersionID
        ,[MonthID] = t.MonthID
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
        ,[KontoID] = f.KontoID
        ,[BeräknatPeriodiseratBelopp] = f.Rest * 1e0 / f.NrOfMonths
    into #fact_Projekt_Periodisering_Planning
    from #periodiseringsunderlag f
        inner join dw.dim_Planeringsperiod_Projekt t on
            t.MonthID >= f.StartMonthID
            and t.MonthID <= f.EndMonthID
        left join dw.fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader mm on
            mm.FCProjectID = f.FCProjectID
            and mm.FCVersionID = f.FCVersionID
            and mm.MonthID = t.MonthID
            -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
            and mm.KontoID = f.KontoID
    where
        mm.MonthID is null
        and
        (
            f.NrOfMonths > 0
        )

    union all
    select
        [FCProjectID] = f.FCProjectID
        ,[FCVersionID] = f.FCVersionID
        ,[MonthID] = t.MonthID
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
        ,[KontoID] = f.KontoID
        ,[BeräknatPeriodiseratBelopp] = f.Rest * 1e0
    from
        #periodiseringsunderlag f
        inner join dw.dim_Planeringsperiod_Projekt t on
                t.MonthID = f.EndMonthID
    where
        (
            f.NrOfMonths <= 0
        )

    declare @RowsAffected int = 0
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
		,@EventTitle = '[app].[SyncTable]'
		,@Description = null -- Beskrivning sätts i efterföljande kod

    -- Säkerställ att alla projekt som synkroniseras filtreras ut i @TargetTable via @TargetFilter
    -- Detta säkerställer att vi endast tar bort rader kopplat till våran källas FCProjectID och FCVersionID
    -- declare @IncUpdate int = 1
    declare @TargetFilter nvarchar(4000) = 
        'exists(
            select 1
            from
                #fact_Projekt_Periodisering_Planning sync_src
            where
                sync_src.FCProjectID = dw.fact_Projekt_Periodisering_Planning_Calc.FCProjectID
                and sync_src.FCVersionID = dw.fact_Projekt_Periodisering_Planning_Calc.FCVersionID
				'
                + 
                iif(
                    @Incupdate = 1        
                    -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
                    ,'and sync_src.KontoID = dw.fact_Projekt_Periodisering_Planning_Calc.KontoID' 
                    ,''
                ) 
                + '
            )'

    exec @RowsAffected = [app].[SyncTable]
        @SourceTable = '#fact_Projekt_Periodisering_Planning'
        ,@TargetTable = '[dw].[fact_Projekt_Periodisering_Planning_Calc]'
        ,@TargetFilter = @TargetFilter
        ,@DeleteMode = 1
        ,@SupressWarnings = 1
        ,@Debug = 0

    declare @RowsAffectedDescription nvarchar(max) = concat('Rows updated: ', @RowsAffected)
    exec app.LogEventStop @EventIDStack = @EventIDStack out, @Description = @RowsAffectedDescription

	if @RowsAffected > 0
	begin
		if @Incupdate = 1
		begin
			--Används för att vänta på OnCubeUpdated
			insert into [dbo].[FCproject_TriggerIncUpdateEvent]
			(
			   [WaitForEvents]
			)
			values(1)
		end
	end

    exec app.LogEventStop @EventIDStack = @EventIDStack out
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

------- INSIKT_DW\dw\PROCEDURE\ETL_Fact_Projekt_Periodisering_Calc.sql -----END



GO
