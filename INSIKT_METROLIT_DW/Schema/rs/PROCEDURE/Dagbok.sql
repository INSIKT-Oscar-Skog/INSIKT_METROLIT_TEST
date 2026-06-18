SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [rs].[Dagbok]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_FCObjectID int = null
	,@INSIKT_FCObjectDwID int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
	--,@DateID int = null
as
--
-- Standardvariabler
-- select * from app.eventlog order by id desc
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @Type nvarchar(4000), @ParamList nvarchar(4000), @ParentEventID int
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
set xact_abort, nocount on;
  
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    declare @Desc nvarchar(max) = concat('@INSIKT_FCProjectID='	,@INSIKT_FCProjectID	 ,','
										 ,'@INSIKT_FCObjectID='		,@INSIKT_FCObjectID		 ,','
										 ,'@INSIKT_FCObjectDwID='	,@INSIKT_FCObjectDwID	 ,','
										 ,'@INSIKT_UserID='			,@INSIKT_UserID			 ,','
										 ,'@INSIKT_UserName='		,@INSIKT_UserName		 ,','
										 ,'@INSIKT_LanguageID='		,@INSIKT_LanguageID		 ,','
										 )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Dagbok'
            ,@Description = @Desc

	;with byggdag as
	(
		select
			[FCProjectID]
			,[Datum] = [Property_Datum]
			,[Byggdag] = ROW_NUMBER() over (partition by [FCProjectID] order by [Property_Datum])
		from [insikt].[FCObject_Dagbok]
		where
			[FCProjectID] = @INSIKT_FCProjectID
			and ISNULL([IsDeleted], 0) = 0
	)

	select
		[ID] = f.[ID]
		,[FCObjectID] = f.[FCObjectID]
		,[FCProjectID] = f.[FCProjectID]
		,[Projektnamn] = fcp.[DisplayName]
		,[Vecka] = t.[Week]
		,[Veckodag] = t.[DayOfWeekName]
		--,[DateID] = f.[Property_Datum]
		,[Datum] = t.[DateName]
		,[Byggdag] = b.[Byggdag]
		,[Tid] = FORMAT(DATEADD(MINUTE, ISNULL(f.[Property_Tid], 0), '00:00:00'), 'HH:mm') 
		--,[Tid_EM] = FORMAT(DATEADD(MINUTE, ISNULL(f.[Property_Tid_EM], 0), '00:00:00'), 'HH:mm') 
		,[Temp] = ISNULL(f.[Property_Temp], 0)
		--,[Temp_EM] = ISNULL(f.[Property_Temp_EM], 0)
		,[Väder] = ISNULL(väder.[DisplayName], 'Ej angivet')
		,[Vind] = ISNULL(f.Property_Vind, 0)
		--,[Väder_EM] = ISNULL(väder_EM.[DisplayName], 'Ej angivet')
		,[Godkänd] = f.[Property_Godkänd]
		,[Godkänd av] = ISNULL(usg.[FullName], '')
		,[Notering] = f.Property_Notering
		,[Författare] = författare.[FullName]
	--select * 
	from [insikt].[FCObject_Dagbok] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[Property_Datum]
		left join [dw].[base_DagbokVäder] väder on 
			väder.[DagbokVäderID] = f.[Property_Väder]
		left join [INSIKT_metrolit_SYS].[dbo].[UserSecurityGroup] usg on 
			usg.[UserID] = f.[Property_Godkänd_Av]
		left join [INSIKT_metrolit_SYS].[dbo].[UserSecurityGroup] författare on
			författare.UserID = f.CreatedByUserID
		inner join byggdag b on 
			b.[FCProjectID] = f.[FCProjectID]
			and b.[Datum] = f.[Property_Datum]
	where
		[ID] = @INSIKT_FCObjectDwID
	--	or 
	--	(
	--		f.[FCProjectID] = @INSIKT_FCProjectID
	--		and f.[Property_Datum] = @DateID
	--	)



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
