SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [dbo].[ETL_Fact_Projekt_JusteradProjektKalkyl]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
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
			,@EventTitle = 'ETL_Fact_Projekt_JusteradProjektKalkyl_ToRelated'
			,@Description = ''


	



	 declare @TargetFilter nvarchar(1000) = 'FCObjectRadID = ' + cast(@ObjectReferenceID as nvarchar(500))
		/*concat_ws
		(
			' or '
			,'FCObjectRadID = ' + cast(@ObjectReferenceID as nvarchar(500))
			
			,iif(@IncUpdate = 1, 'exists(select 1 from #Fact_JusteraProjektKalkyler sync_src where sync_src.FCObjectRadID = dw.fact_JusteraProjektKalkyler_Kopia_UTV.FCObjectRadID)', null)
		)*/


	  drop table if exists #Fact_JusteraProjektKalkyler


	  select
		FCObjectRadID		= f.[ID]
		,FCProjectID		= f.[FCProjectID]
		,KopplatKontoID		= f.[Property_Kontomappning] 
		,Summa				= cast(IIF(ISNULL(f.[IsDeleted], 0) = 0, f.[Property_Summa],0) as decimal (28,8))
		into #Fact_JusteraProjektKalkyler
	from
	 [INSIKT_METROLIT_DW].insikt.FCObject_JusteraProjektKalkyl f
		where 
				 (
					(
					f.[ID] = @ObjectReferenceID
					or @ObjectReferenceID is null
					)
				)


	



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
