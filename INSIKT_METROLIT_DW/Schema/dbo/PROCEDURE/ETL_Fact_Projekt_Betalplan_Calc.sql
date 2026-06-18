SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_Fact_Projekt_Betalplan_Calc]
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
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
            ,@EventObject = @ProcName
            ,@EventTitle = 'ETL_fact_Project_Betalplan_Calc'
            ,@Description = 'Beräknar summaraderna för betalplanen'

	declare @IncUpdate int = (select app.CheckParamType(isnull(@Type,'Full'),'IncUpdate'))
	declare @RowType int = 222


	select distinct
		FCProjectID
		,FCVersionID
	into #Combos
		-- select * 
	from
		dw.fact_Projekt_Betalplan_Planning_Sum f
	where
		(f.NrOfIncUpdateRows > 0 
		or @IncUpdate = 0)
		and (
				(
					f.BetalplanRadID >= 3
					and f.BetalplanRadID <= 52  -- 53 är sista inmatningsbara raden i betalplanen
				)
				or 
				(	
					f.BetalplanRadID >= 63
					and f.BetalplanRadID <= 112  -- 112 är sista inmatningsbara raden i betalplanen
				)
			)
    select
        [f].[FCProjectID]
        ,[f].[FCVersionID]
        ,[f].[BetalplanRadID]
        ,[f].[MonthID]
        ,[f].[PlanningAmount]
        ,ExistsInWriteTable = 0
        ,RowTypeID = @RowType
        ,IncUpdate = 1
    into #fact_Projekt_Betalplan_Planning_Sum
    from
        [dw].[fact_Projekt_Betalplan_Planning_Sum_Belopp_Total] f
            inner join #Combos c on 
                f.FCProjectID = c.FCProjectID
                and f.FCVersionID = c.FCVersionID
    -- where
    --     f.FCProjectID = 8

    exec app.SyncTable 
        @SourceTable = '#fact_Projekt_Betalplan_Planning_Sum'
        ,@TargetTable = '[dw].[fact_Projekt_Betalplan_Planning_Sum]'
        ,@JoinColumns = '[FCProjectID],[FCVersionID],[BetalplanRadID],[MonthID]'
        ,@DeleteMode = 3
        ,@Debug = 0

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
