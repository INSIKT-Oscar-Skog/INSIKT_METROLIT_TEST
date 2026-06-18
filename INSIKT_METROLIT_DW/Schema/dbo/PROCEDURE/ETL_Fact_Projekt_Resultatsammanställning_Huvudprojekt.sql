SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [dbo].[ETL_Fact_Projekt_Resultatsammanställning_Huvudprojekt]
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
			,@EventTitle = 'ETL_Fact_Projekt_Resultatsammanställning_Huvudprojekt'
			,@Description = ''

		declare @IncUpdate int = [app].[CheckParamType] (isnull(@Type, 'Full'), 'Incupdate')


		select
			f.*
		into
			#fact_Projekt_Resultatsammanställning_Huvudprojekt
			--select *
		from
			dw.fact_Projekt_Resultatsammanställning_Huvudprojekt_SourceView f		
			
		if @TranCount = 0 begin tran


		declare @RowsAffected int = 0
		exec @RowsAffected = app.SyncTable 
			@SourceTable = '#fact_Projekt_Resultatsammanställning_Huvudprojekt'
			,@TargetTable = 'dw.fact_Projekt_Resultatsammanställning_Huvudprojekt'
			,@TargetFilter = 'exists (
								select 1 
								from #fact_Projekt_Resultatsammanställning_Huvudprojekt src 
								where 
									src.[FCProjectID] = [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt].[FCProjectID]
									and src.[FCVersionID] = [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt].[FCVersionID]
									and src.[ResultatsammanställningID] = [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt].[ResultatsammanställningID]
								)'
			,@DeleteMode = 1 --1 = Borttagna rader raderas, 2 = Borttagna rader markeras som borttagna via flaggan IsDeleted,  3 = Borttagna lämnas kvar (endast insert/update)
			,@Debug = 0


		if @TranCount = 0 commit tran	
		
	exec app.LogEventStop @EventIDStack = @EventIDStack out
	-- Stop
	--------------------------------------------------------------------------
	
end try
begin catch	
	--
	-- Rulla tillbaka eventualla transaktioner startade i den här proceduren och logga fel.
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end catch

GO
