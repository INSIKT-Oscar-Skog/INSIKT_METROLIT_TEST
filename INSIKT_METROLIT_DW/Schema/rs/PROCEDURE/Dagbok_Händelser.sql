SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE procedure [rs].[Dagbok_Händelser]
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
--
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
            ,@EventTitle = 'RS: Dagbok händelser'
            ,@Description = @Desc

	;with rownumberedcomments as (
		select 
			[FCObjectID] = fc.[FCObjectID]
			,[Comment] = fc.[Comment]
			,[RowNumber] = ROW_NUMBER() over (partition by fc.[FCObjectID] order by (select null))
		from [INSIKT_METROLIT_SYS].[dbo].[FCObjectComment] fc
			inner join [insikt].[FCObject_Dagbok_Händelser] händelser on 
				händelser.[FCObjectID] = fc.[FCObjectID]
			inner join [insikt].[FCObject_Dagbok] dagbok on 
				dagbok.[FCProjectID] = händelser.[FCProjectID]
				and dagbok.[Property_Datum] = händelser.[Property_Datum]
		where
			dagbok.[ID] = @INSIKT_FCObjectDwID
		--	or 
		--	(
		--		händelser.[FCProjectID] = @INSIKT_FCProjectID
		--		and händelser.[Property_Datum] = @DateID
		--	)
	)
	select
		[FCObjectID] = fc.[FCObjectID],
		[Comment] = STRING_AGG(
			case 
				when [RowNumber] = 1 then fc.[Comment] -- no html wrapping for the first row
				else '<p dir="ltr"><span style="white-space: pre-wrap">' + fc.[Comment] + '</span></p>' -- wrap subsequent rows in <p> tags
			end, ''
		)
	into #Kommentarer
	from rownumberedcomments fc
	group by
		fc.[FCObjectID];

	select
		[ID] = f.[ID]
		,[FCObjectID] = f.[FCObjectID]
		,[FCProjectID] = f.[FCProjectID]
	--	,[DateID] = f.[Property_Datum]
		,[Vad] = vad.[DisplayName]
		,[Vem] = vem.[DisplayName]
		,[Vem_till] = vem_till.[DisplayName]
		,[ÄTA_nr] = ÄTA.Property_Nr --concat(äta.[Property_Nr], ' ', äta.[Property_Namn])
		,[Notering] = isnull(kommentarer.[Comment],f.Property_Notering)
		-- select *
	from [insikt].[FCObject_Dagbok_Händelser] f
		inner join [insikt].[FCObject_Dagbok] dagbok on 
			dagbok.[FCProjectID] = f.[FCProjectID]
			and dagbok.[Property_Datum] = f.[Property_Datum]
		left join #Kommentarer kommentarer on 
			kommentarer.[FCObjectID] = f.[FCObjectID]
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[Property_Datum]
		inner join [dw].[base_DagbokHändelserVad] vad on 
			vad.[DagbokHändelserVadID] = f.[Property_Vad]
		inner join [dw].[base_DagbokHändelserVem] vem on 
			vem.[DagbokHändelserVemID] = f.[Property_Vem]
		inner join [dw].[base_DagbokHändelserVem] vem_till on 
			vem_till.[DagbokHändelserVemID] = f.[Property_Vem_Till]
		left join [insikt].[FCObject_ÄTA] ÄTA on 
			ÄTA.id = f.Property_ÄTA_NR 
	where
		dagbok.[ID] = @INSIKT_FCObjectDwID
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
