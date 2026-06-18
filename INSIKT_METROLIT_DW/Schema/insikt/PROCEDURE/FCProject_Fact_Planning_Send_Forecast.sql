SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [insikt].[FCProject_Fact_Planning_Send_Forecast]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@FCProjectID int
	,@FCVersionID int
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
			,@EventTitle = 'FCProject_Fact_Planning_Send_Forecast'
			,@Description = ''



		

		/*Vi sätter deleteflag = 1 här på projektet som vi laddar in en ny kalkyl på
		Denna kommer sedan i jobbet att köra delete på dom gamla raderna i unit4 och endast posta dom nya*/

			--declare @FCProjectID int = 290
			--declare @FCVersionID int = 1010

		
        if(@FCVersionID = 1011)
		begin
			RAISERROR('Version 1011 är låst för ändringar', 16, 1)
		end
		

		drop table if exists #combo
		select
			ProjektCode = fcp.Code
			,HuvudprojectCode = fcpSource.ParentCode
		into #combo
		from
			dw.base_FCProject fcp
			inner join [insikt].[FCProject_SourceView] fcpSource on
				fcpSource.ProjektID = fcp.ProjektID
		where
			fcp.FCProjectID = @FCProjectID
		
		update sf
		set sf.deleteFlag = 1
			,sf.SA_SendStatusID = 0
		from
		[INSIKT_METROLIT_SA].unit4.Send_Forecasts sf
			inner join #combo c on
				c.HuvudprojectCode = sf.dim2
				and c.ProjektCode = sf.dim4
		
		


		--declare @FCProjectID int = 290
		--declare @FCVersionID int = 1010

		drop table if exists #RSIntäkt
		drop table if exists #RSKostnad
		drop table if exists #send_forecast_sync

		select
			FCProjectID
			,FCVersionID
			,RSBelopp = SUM(rs.RSBelopp)
		into #RSIntäkt
		from
			dw.fact_Projekt_Resultatsammanställning_Sum rs
		where
			rs.ResultatsammanställningID in (1,2,3,4,5)
		group by 
			rs.FCProjectID
			,rs.FCVersionID


		select
			FCProjectID
			,FCVersionID
			,RSBelopp = SUM(rs.RSBelopp)
		into #RSKostnad
		from
			dw.fact_Projekt_Resultatsammanställning_Sum rs
		where
			rs.ResultatsammanställningID in (7,8)
		group by 
			rs.FCProjectID
			,rs.FCVersionID

		
		

		select
			[client] = '34' -- bolag
			,[version] = 'SP' -- ska alltid vara SP
			,[transactionId] = -1 --case when forecastResponse.transactionId is null then -1 else forecastResponse.transactionId end 
			,[account] = '3011'
			,[curAmount] = cast(ROUND(rsIntäkt.RSBelopp,0) as int)
			,[deleteFlag] = 0
			,[SA_SendStatusId] = 0
			,[SA_SendSourceId] = concat_ws(':', cast(rsIntäkt.[FCProjectID] as nvarchar(10)), cast (rsIntäkt.[FCVersionID] as nvarchar(10)),'3011')
			,[att2Id] = 'B0'
			,[att4Id] = 'BF'
			,[dim1] = ''
			,[dim2]   = fcpSource.ParentCode -- Huvudprojektet
			,[dim4]   = fcp.Code -- underprojekt
			,[periodFrom] = fcVersion.PeriodMonth
			,[periodTo] = fcVersion.PeriodMonth
		into #send_forecast_sync
		from
			#RSIntäkt rsIntäkt
			inner join [INSIKT_METROLIT_SYS].dbo.FCVersion fcVersion on
				fcVersion.ID = rsIntäkt.FCVersionID
			inner join dw.base_FCProject fcp on
				fcp.FCProjectID = rsIntäkt.FCProjectID
			inner join [insikt].[FCProject_SourceView] fcpSource on
				fcpSource.ProjektID = fcp.ProjektID
		where
			rsIntäkt.FCProjectID = @FCProjectID
			and rsIntäkt.FCVersionID = @FCVersionID
		union all
		select
			[client] = '34' -- bolag
			,[version] = 'SP' -- ska alltid vara SP
			,[transactionId] = -1 --case when forecastResponse.transactionId is null then -1 else forecastResponse.transactionId end 
			,[account] = '4011'
			,[curAmount] = cast(ROUND(rsKost.RSBelopp,0) as int)
			,[deleteFlag] = 0
			,[SA_SendStatusId] = 0
			,[SA_SendSourceId] = concat_ws(':', cast(rsKost.[FCProjectID] as nvarchar(10)), cast (rsKost.[FCVersionID] as nvarchar(10)),'4011')
			,[att2Id] = 'B0'
			,[att4Id] = 'BF'
			,[dim1] = ''
			,[dim2]   = fcpSource.ParentCode -- Huvudprojektet
			,[dim4]   = fcp.Code -- underprojekt
			,[periodFrom] = fcVersion.PeriodMonth
			,[periodTo] = fcVersion.PeriodMonth 
		from
			#RSKostnad rsKost
			inner join [INSIKT_METROLIT_SYS].dbo.FCVersion fcVersion on
				fcVersion.ID = rsKost.FCVersionID
			inner join dw.base_FCProject fcp on
				fcp.FCProjectID = rsKost.FCProjectID
			inner join [insikt].[FCProject_SourceView] fcpSource on
				fcpSource.ProjektID = fcp.ProjektID
		where
			rsKost.FCProjectID = @FCProjectID
			and rsKost.FCVersionID = @FCVersionID



		
		/*

		Här kör vi union på resultatsammanställningen
		vet inte vad det är för konto + vi måste få in prognos intäkt (summan) i DW:et. Den verkar ligga i kuben nu.

		*/

		--select * into insikt.FCProject_SendForecast_raiseDevTjohej from #send_forecast_sync


			--select * from #send_forecast_sync
			--select * from [INSIKT_METROLIT_SA].[unit4].[Send_Forecasts_Response]
			--where SA_SendSourceId in (select SA_SendSourceId from #send_forecast_sync)

		exec app.SyncTable
				@SourceTable = '#send_forecast_sync'
				,@TargetTable = '[INSIKT_METROLIT_SA].[unit4].[Send_Forecasts]'
				,@JoinColumns = 'SA_SendSourceID,transactionId'
				,@DeleteMode = 3


		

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
