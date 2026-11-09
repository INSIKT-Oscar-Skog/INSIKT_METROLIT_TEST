SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE procedure [rs].[Dagbok_NärvaroArbetsstyrka]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_FCObjectID int = null
	,@INSIKT_FCObjectDwID int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
--	,@DateID int = null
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
            ,@EventTitle = 'RS: Dagbok närvaro arbetsstyrka'
            ,@Description = @Desc

	;with rownumberedcomments as (
		select 
			[FCObjectID] = fc.[FCObjectID]
			,[Comment] = fc.[Comment]
			,[RowNumber] = ROW_NUMBER() over (partition by fc.[FCObjectID] order by (select null))
		from [INSIKT_METROLIT_SYS].[dbo].[fcobjectcomment] fc
			inner join [insikt].[fcobject_dagbok_närvaro_arbetsstyrka] närvaro on 
				närvaro.[FCObjectID] = fc.[FCObjectID]
			inner join [insikt].[fcobject_dagbok] dagbok on 
				dagbok.[FCProjectID] = närvaro.[FCProjectID]
				and dagbok.[Property_Datum] = närvaro.[Property_Datum]
		where
			dagbok.[ID] = @INSIKT_FCObjectDwID
		--	or 
		--	(
		--		närvaro.[FCProjectID] = @INSIKT_FCProjectID
		--		and närvaro.[Property_Datum] = @DateID
		--	)
	)

	select
		[fcobjectid] = fc.[FCObjectID],
		[Comment] =  
		STRING_AGG(
			case 
				when [RowNumber] = 1 then fc.[Comment] -- no html wrapping for the first row
				else '<p dir="ltr"><span style="white-space: pre-wrap">' + fc.[Comment] + '</span></p>' -- wrap subsequent rows in <p> tags
			end, ''
		)
	into #Noteringar
	from rownumberedcomments fc
	group by
		fc.[FCObjectID];

	select
		[ID] = f.[ID]
		,[FCObjectID] = f.[FCObjectID]
		,[FCProjectID] = f.[FCProjectID]
		,[Projektnamn] = fcp.[DisplayName]
	--	,[DateID] = f.[Property_Datum]
		,[Datum] = t.[DateName]
		,[Leverantör] = CASE 
							WHEN f.Property_Leverantör = 99999
							THEN 'Metrolit Byggnads AB'
							ELSE lev.[DisplayName]
						end
							--lev.[DisplayName]
		,[Yrkeskategori] = yrkeskategori.[DisplayName] --f.[Property_Yrkeskategori] 
		,[ÄTA] = äta.[Property_Namn]
		,[Egen] = f.[Property_Egen_st]
		--,[UE_H] = f.[Property_UESE_h]
		--,[Egen_H] = f.[Property_Egen_h]
		,[UE] = f.[Property_UESE_st]
		,[Notering] = f.[Property_Notering]--notering.[Comment]
	--select *
	from [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka] f
		inner join [insikt].[FCObject_Dagbok] dagbok on 
			dagbok.[FCProjectID] = f.[FCProjectID]
			and dagbok.[Property_Datum] = f.[Property_Datum]
		--left join #Noteringar notering on 
		--	notering.[FCObjectID] = f.[FCObjectID]
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[Property_Datum]
		left join [dw].[base_Leverantör] lev on 
		lev.[LeverantörID] = f.[Property_Leverantör]
		inner join [dw].[base_DagbokYrkeskategori] yrkeskategori on 
			yrkeskategori.[DagbokYrkeskategoriID] = f.[Property_Yrkeskategori]
		left join [insikt].[FCObject_ÄTA] äta on 
			äta.[ID] = f.[Property_ÄTA]
		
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
