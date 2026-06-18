SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [insikt].[FCProject_Updated]
	@FCProjectID int
	,@UserID int
	,@parentProjectID int = null
	,@ParentEventID int = NULL

AS
begin try
	--
	-- Standardvariabler
	--
	declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
	set @ProcName = app.GetObjectFullName(@@procid)
	set @TranCount = @@trancount

    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
	declare @LogDescription nvarchar(max),@EventName nvarchar(50)
    select @LogDescription = 'FCProjectID ' + cast(@FCProjectID as nvarchar(max)) + ' har uppdaterats'

  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'FCProject_Updated'
            ,@Description = @LogDescription


	
	--
	--Processa projektdimension  
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 1
	--
	-- kommenterat ut detta. Vet inte vem som har det som test men onödigt att köra hela tiden. Får ligga kvar om någon vill felsöka. bc\triandori
	--drop table if exists insikt.XXX_projectPropertyValues
	--
	--select	
	--	*
	--into insikt.XXX_projectPropertyValues
	--from
	--	#projectPropertyValues

	--select * from  insikt.XXX_projectPropertyValues
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on 
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 1
			and ppv.HasChanged = 1
		)
	begin 
		declare @DynXMLA nvarchar(max)
		set @DynXMLA = 
			'<Batch xmlns="http://schemas.microsoft.com/analysisservices/2003/engine">
			  <Process xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ddl2="http://schemas.microsoft.com/analysisservices/2003/engine/2" xmlns:ddl2_2="http://schemas.microsoft.com/analysisservices/2003/engine/2/2" xmlns:ddl100_100="http://schemas.microsoft.com/analysisservices/2008/engine/100/100" xmlns:ddl200="http://schemas.microsoft.com/analysisservices/2010/engine/200" xmlns:ddl200_200="http://schemas.microsoft.com/analysisservices/2010/engine/200/200">
				<Object>
					<DatabaseID>INSIKT_METROLIT_Projekt</DatabaseID>
					<DimensionID>Projektplanering</DimensionID>
				</Object>
				<Type>ProcessUpdate</Type>
				<WriteBackTableCreation>UseExisting</WriteBackTableCreation>
			  </Process>
			</Batch>'
		--print @DynXMLA
		exec (@DynXMLA) at [INSIKT_METROLIT_AS]
	end

	exec [dbo].[ETL_DimensionPart_FCProject]
		@Type = 'FCProject_Updated'
		,@FCProjectID = @FCProjectID
	--
	--Ladda om utfall  
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 2
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on 
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 2 
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCproject_TriggerIncUpdateEvent(FCProjectID, ProcessAdd_Utfall)
		values (@FCProjectID, 1)
	end



	--
	--Ladda om resultatsammanställning 
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 3
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on 
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 3 
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCproject_TriggerIncUpdateEvent(FCProjectID, TriggerEvent_Resultatsammanställning)
		values (@FCProjectID, 1)
	end

	--
	-- Räkna om betalplan
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 4
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on -- Kontraksumma, Innehålletbelopp och Totalt Innehålletbelopp
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 4 -- Räkna om betalplan
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCproject_TriggerIncUpdateEvent(FCProjectID, ProcessAdd_Betalplan)
		values (@FCProjectID, 1)
	end

	-- 
	-- Räkna om budget
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 5
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on -- Timpris
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 5 -- Räkna om budget
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCProject_TriggerIncUpdateEvent(FCProjectID, [TriggerEvent_FCProject_JusteradProjektKalkyl])
		values (@FCProjectID, 1)
	end

	--
	-- Räkna om kostnader
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 6
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on -- UE/UE-INST, Material, Konsult, Hjälpmedel enligt ab/abt 
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 6 -- Räkna om kostnader
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCProject_TriggerIncUpdateEvent(FCProjectID, TriggerEvent_FCProject_Kostnader)
		values (@FCProjectID, 1)
	end

	--
	-- Räkna om kontraktssumma och summera upp till huvudprojekt
	--select * from [insikt].[FCProjectEventCurrentConfiguration] where FCProjectEventID = 7
	--
	if exists(
		select 1 
		from #projectPropertyValues ppv
			inner join [insikt].[FCProjectPropertyEventRelation] e on -- Kontraktssumma
				e.FCProjectPropertyID = ppv.FCProjectPropertyID
		where 
			e.FCProjectEventID = 7 -- Summera om kontraktssumman till huvudprojekt
			and ppv.HasChanged = 1
		)
	begin 
		insert into dbo.FCProject_TriggerIncUpdateEvent(FCProjectID, TriggerEvent_FCProject_Kontaktssumma)
		values (@FCProjectID, 1)
	end

	-- exec dbo.Create_FCProject_UpdateFCRole_ProjectProperties --För att trigga procedur när Övriga medlemmar väljs på projektkort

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
