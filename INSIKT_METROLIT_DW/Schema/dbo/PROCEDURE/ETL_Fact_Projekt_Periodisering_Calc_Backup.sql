SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create procedure [dbo].[ETL_Fact_Projekt_Periodisering_Calc_Backup]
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
                    
    --	Säkerställ att alla projekt som synkroniseras filtreras ut i @TargetTable via @TargetFilter
    --	Detta säkerställer att vi endast tar bort rader kopplat till våran källas FCProjectID och FCVersionID
    declare @TargetFilter nvarchar(4000) = 'exists(
            select 1
            from
                #fact_Projekt_Periodisering_Planning sync_src
            where
                sync_src.FCProjectID = dw.fact_Projekt_Periodisering_Planning_Calc.FCProjectID
                and sync_src.FCVersionID = dw.fact_Projekt_Periodisering_Planning_Calc.FCVersionID
				'+iif(@Incupdate=1,
				-- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
				'
					and sync_src.KontoID = dw.fact_Projekt_Periodisering_Planning_Calc.KontoID
					','')+'
            )'
    -- Hämta utfall, kalkyl och periodisering
    -- Kalkyl måste finnas för att kunna periodisera ett projekt
    ;with TriggerTable as (
        select distinct 
            [FCProjectID]
            ,Incupdate = 1
        from 
            dbo.FCProject_TriggerIncUpdateEvent_ProcessAdd_Periodisering f
    )
	select
		[FCProjectID] = kalkyl.[FCProjectID]
		,[FCVersionID] = kalkyl.[FCVersionID]
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
		,[KontoID] = kalkyl.[KontoID]
        -- Om periodiseringsmetod är manuell ska rest vara 0 för att kunna räkna bort periodisering
        ,Rest = iif(metod.PeriodiseringsMetod = 'Manuell', 0, kalkyl.[Kalkyl] - ISNULL(periodisering.PeriodiseratBelopp, 0) - isnull(utfall.Amount,0))
        ,AntalManuellaMånader = isnull(periodisering.AntalManuellaMånader, 0) --  Om variabeln för exkludering är satt undantas månader med manuell periodisering
        ,StartMonthID = 
        (
            select max(MonthID)
            from
                (
                values
                    (p.StartMonthID) -- Projektets startmånad
                    ,(app.MonthID(app.DateAddMonth(utfall.MonthID * 100 + 1, 1))) -- Senaste utfallsmånaden + 1
                    ,(app.MonthID(app.DateAddMonth(app.MonthID(app.GetDateID(getdate())) * 100 + 1, 1))) --Innevarande månad + 1
                    --,(metod.StartMonthID) -- 
                ) as m (MonthID)
        )
        ,EndMonthID = 
        (
            select min(MonthID)
            from
                (
                values
                    (p.EndMonthID) -- Projektets slutmånad
                    ,(metod.EndMonthID) -- 
                ) as m (MonthID)
        )
    into #periodiseringsunderlag
	 
	from dw.fact_Projekt_Periodisering_Planning_Underlag_Kalkyl kalkyl
		inner join [dw].[base_FCProject] p on
			p.[FCProjectID] = kalkyl.[FCProjectID]
        inner join insikt.FCProject_Versions versions on
            versions.FCProjectID = kalkyl.FCProjectID
            and versions.FCVersionID = kalkyl.FCVersionID
            and versions.ProcessIsWriteEnabled = 1
		left join [dw].[fact_Projekt_Periodisering_Planning_Underlag_Utfall] utfall on
			utfall.FCProjectID = kalkyl.FCProjectID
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
        left join TriggerTable triggerTable on
            triggerTable.FCProjectID = kalkyl.FCProjectID
	where
		(
			p.FCProjectID = @FCProjectID
			and p.IsDeleted = 0)
			or (
			@FCProjectID is null
			and p.IsDeleted = 0
			and (
					@Incupdate = 0
					or kalkyl.NrOfIncUpdateRows > 0
					or periodisering.NrOfIncUpdateRows > 0
                    or triggerTable.incupdate = 1
                    -- fler sumvyer måste läggas till här
				)
        )
    --select * from #periodiseringsunderlag
    -- Beräknad kolumn för nrofmonths
    alter table #periodiseringsunderlag
    add NrOfMonths as (datediff(month, 
                                        convert(datetime,convert(char(8),nullif(StartMonthID*100+1, 0)), 112), 
                                        convert(datetime,convert(char(8),nullif(EndMonthID*100+1, 0)), 112)
                                        ) + 1 - AntalManuellaMånader)

    select
        [FCProjectID] = [f].[FCProjectID]
        ,[FCVersionID] = f.FCVersionID
        ,[MonthID] = t.MonthID
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
		,[KontoID] = f.KontoID
        ,[BeräknatPeriodiseratBelopp] = [f].[Rest] * 1e0 / f.NrOfMonths
    into
        #fact_Projekt_Periodisering_Planning
    from
        #periodiseringsunderlag f
        inner join dw.dim_PlanningPeriod t on
                t.MonthID >= f.StartMonthID
				and t.[MonthID] <= f.EndMonthID
        left join dw.fact_Projekt_Periodisering_Planning_Underlag_ManuellaMånader mm on
            mm.FCProjectID = f.FCProjectID
            and mm.FCVersionID = f.FCVersionID
            and mm.MonthID = t.[MonthID]
            -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
			and mm.KontoID = f.KontoID
    where
        mm.MonthID is null
        and
        (
            f.NrOfMonths > 0
        )

    declare @RowsAffected int = 0
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
		,@EventTitle = '[app].[SyncTable]'
		,@Description = null -- Beskrivning sätts i efterföljande kod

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
			--Används för att vänta på oncubeupdated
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

GO
