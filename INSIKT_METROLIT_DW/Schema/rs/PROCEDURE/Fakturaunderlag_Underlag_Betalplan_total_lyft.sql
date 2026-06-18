SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [rs].[Fakturaunderlag_Underlag_Betalplan_total_lyft]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_FCObjectID int = null
	,@INSIKT_FCObjectDwID int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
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
    declare @LogDescription nvarchar(max) = 
        CONCAT('@INSIKT_FCProjectID = ',@INSIKT_FCProjectID,','
                ,'@INSIKT_FCObjectID = ',@INSIKT_FCObjectID,','
                ,'@INSIKT_FCObjectDwID = ',@INSIKT_FCObjectDwID,','
                ,'@INSIKT_UserID = ',@INSIKT_UserID,','
                ,'@INSIKT_UserName = ',@INSIKT_UserName,','
                ,'@INSIKT_LanguageID = ',@INSIKT_LanguageID, ''
                )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_Betalplan_total_lyft'
            ,@Description = @LogDescription


     --declare @INSIKT_FCObjectDwID int = 2
	 --       ,@INSIKT_FCProjectID int = null

	 -- 
	
	if @INSIKT_FCProjectID is null
	begin
		select @INSIKT_FCProjectID = (select FCProjectID from [insikt].[FCObject_Fakturaunderlag] f where f.ID = @INSIKT_FCObjectDwID)
	end


	;with fakturaunderlagrad as
	(
		select --distinct
			FCProjectID = f.FCProjectID
			,Property_Underlag = fRad.Property_Underlag
			-- select * 
		from 
			[insikt].[FCObject_Fakturaunderlag] f
	        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
	            fRad.[Property_Fakturaunderlag] = f.[ID]
	    where 
			fRad.[Property_FakturaunderlagtypID] = 4 
			and f.FCProjectID = @INSIKT_FCProjectID
			and f.ID <= @INSIKT_FCObjectDwID -- för att alltid visa kontraktsumma för nuvarande underlaget och alla föregående.
							                 -- dvs Fakturaunderlag id 1,2,3,4 finns. Vi hämtar id = 2, så då visas totalan för 1 och 2 och inte 1,2,3,4.
		--group by f.FCProjectID
	)
	,
		sumCTE as
	(
		
		select
			FCProjectID = fRad.FCProjectID
			,FaktureratBelopp = SUM(betalplan.FaktureratBelopp)
			,InnehålletBelopp = SUM(betalplan.InnehålletBelopp)
		from
			fakturaunderlagrad fRad
		 inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] betalplan on 
	            betalplan.[FCObjectID] = fRad.[Property_Underlag]
		group by fRad.FCProjectID
	)
		select
			FaktureratBelopp = sct.FaktureratBelopp
			,InnehålletBelopp = sct.InnehålletBelopp
			,Kontraktsumma = kontrakt.Kontraktssumma_45
			,TotaltInnehålletBelopp = kontrakt.[Kontraktssumma_45] * kontrakt.[Totalt innehållet belopp_64]
		from
			[dw].[base_FCProject_FCProjectSource_PropertyValues] kontrakt
			inner join sumCTE sct on
				sct.FCProjectID = kontrakt.FCProjectID


	
	/*
	;with sumCTE as
	(
		select
		FCProjectID = f.FCProjectID
		,FaktureratBelopp = SUM(betalplan.Property_Fakturerat_Belopp)
		,InnehålletBelopp = SUM(betalplan.Property_Innehållet_belopp)
	from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] betalplan on 
            betalplan.[FCObjectID] = fRad.[Property_Underlag]
	where f.ID = @INSIKT_FCObjectDwID and fRad.[Property_FakturaunderlagtypID] = 4
	group by f.FCProjectID
	)
	select
		FaktureratBelopp = sct.FaktureratBelopp
		,InnehålletBelopp = sct.InnehålletBelopp
		,Kontraktsumma = kontrakt.Kontraktssumma_45
		,TotaltInnehålletBelopp = kontrakt.[Kontraktssumma_45] * kontrakt.[Totalt innehållet belopp_64]
	from
		[dw].[base_FCProject_FCProjectSource_PropertyValues] kontrakt
		inner join sumCTE sct on
			sct.FCProjectID = kontrakt.FCProjectID
	

	--select
	--	--FCProjectID = f.FCProjectID
	--	FaktureratBelopp = betalplan.Property_Fakturerat_Belopp
	--	,InnehålletBelopp = betalplan.Property_Innehållet_belopp
	--from [insikt].[FCObject_Fakturaunderlag] f
 --       inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
 --           fRad.[Property_Fakturaunderlag] = f.[ID]
 --       inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan] betalplan on 
 --           betalplan.[FCObjectID] = fRad.[Property_Underlag]
	--where f.ID = @INSIKT_FCObjectDwID and fRad.[Property_FakturaunderlagtypID] = 4
	----group by f.FCProjectID

   */
	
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
