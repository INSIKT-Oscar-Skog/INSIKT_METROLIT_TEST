SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [dbo].[ETL_FCObject_Fakturaunderlag_Skicka]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	,@ObjectReferenceID int = null
	,@FCProjectID int = null
	,@CallFromSA bit = 0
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
			,@EventTitle = 'ETL FCObject Fakturaunderlag skicka'
			,@Description = ''

 	
	--declare @ObjectReferenceID int = 21 --21 är Faktura ROT kund 1 test, 20 är Bygatan underlag tid 1

	--select * from insikt.FCObject_Fakturaunderlag

	drop table if exists #Property_Underlag
	select
		FCProjectID
		,Property_Underlag
		,Property_Fakturaunderlag
	into #Property_Underlag
	from
		insikt.FCObject_Fakturaunderlagsrader
	where
		Property_Fakturaunderlag = @ObjectReferenceID


	drop table if exists #underlagsRader
	select
		FCProjectID = f.FCProjectID
		,FakturaunderlagtypID = f.FakturaunderlagtypID
		,FCObjectID = f.FCObjectID
		,KoppladRad_FCObjectID = f.KoppladRad_FCObjectID
	into #underlagsRader
	--select * 
	from
		insikt.FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag f
	inner join #Property_Underlag pUnderlag on
			pUnderlag.Property_Underlag = f.FCObjectID
			and pUnderlag.FCProjectID = f.FCProjectID
	


		--select * from dw.base_Fakturaunderlagstatus


		  

		  update f
          set [Property_FakturaunderlagstatusID] = case when f.Property_FakturaunderlagstatusID = 3 then 1 else 3 end --Håller på att skickas
              --,[IsReadOnly] = 1 --Lås skrivbarheten
			  -- select * 
          from [insikt].[FCObject_Fakturaunderlag] f
		  inner join #Property_Underlag pUnderlag on
				pUnderlag.Property_Fakturaunderlag = f.ID
				and pUnderlag.FCProjectID = f.FCProjectID
          --where
          --    f.[ID] = @ObjectReferenceID
          
          update fRad
          set [IsReadOnly] = case when isnull(frad.IsReadOnly,0) = 0 then 1 else 0 end--Lås skrivbarheten
		  -- select * 
          from [insikt].[FCObject_Fakturaunderlagsrader] fRad
		  inner join #underlagsRader uRader on
				urader.KoppladRad_FCObjectID = frad.FCObjectID
				and uRader.FCProjectID = frad.FCProjectID
          --where
          --     fRad.[Property_Fakturaunderlag] = @ObjectReferenceID


		update rot
			set rot.IsReadOnly = case when isnull(rot.IsReadOnly,0) = 0 then 1 else 0 end
		from
			insikt.FCObject_Fakturaunderlag_Underlag_ROT rot
			inner join #underlagsRader u on
					rot.FCObjectID = u.FCObjectID
				and rot.FCProjectID = u.FCProjectID

		update tid
			set tid.IsReadOnly = case when isnull(tid.IsReadOnly,0) = 0 then 1 else 0 end
				,tid.[Property_FakturaunderlagstatusID] = case when tid.Property_FakturaunderlagstatusID = 2 then 3 else 2 end
		from
			insikt.FCObject_Fakturaunderlag_Underlag_Tid tid
			inner join #underlagsRader u on
					tid.FCObjectID = u.FCObjectID
				and tid.FCProjectID = u.FCProjectID

		

		update kostnader 
			set kostnader.IsReadOnly = case when isnull(kostnader.IsReadOnly,0) = 0 then 1 else 0 end
				,kostnader.[Property_FakturaunderlagstatusID] = case when kostnader.Property_FakturaunderlagstatusID = 2 then 3 else 2 end
		from
			insikt.FCObject_Fakturaunderlag_Underlag_Kostnader kostnader
			inner join #underlagsRader u on
					kostnader.FCObjectID = u.FCObjectID
				and kostnader.FCProjectID = u.FCProjectID

		update bplan
			set bplan.IsReadOnly = case when isnull(bplan.IsReadOnly,0) = 0 then 1 else 0 end
				,bplan.[Property_FakturaunderlagstatusID] = case when bplan.Property_FakturaunderlagstatusID = 2 then 3 else 2 end
		from
			insikt.FCObject_Fakturaunderlag_Underlag_Betalplan bplan
			inner join #underlagsRader u on
					bplan.FCObjectID = u.FCObjectID
				and bplan.FCProjectID = u.FCProjectID


		
	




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
