SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--
-- Eventhantering för FCObject: Resurser
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 28
*/
CREATE procedure [insikt].[FCObject_EventValidation_Resurser]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Anställd int = NULL
    ,@Roll nvarchar(3000) = NULL
    ,@Schablon float = NULL
    ,@Från_datum datetime = NULL
    ,@Till_datum datetime = NULL
 -- ,@Skapa_nytt_Àpris bit = null
    ,@TjänstemanArbetare int = NULL
    ,@Àpris float = NULL
 --   ,@ResursID nvarchar(3000) = NULL
	,@ParentEventID int = null
    ,@Old_Anställd int = null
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
    declare @LogDescription nvarchar(max)
    select @LogDescription =
        '@EventName = ''' + @EventName + ''''
        + iif(@ID is null, N'', N', @ID = ' + cast(@ID as nvarchar(max)))
        + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + cast(@FCObjectID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Anställd is null, N'', N', @Anställd = ' + cast(@Anställd as nvarchar(max)))
        + iif(@Roll is null, N'', N', @Roll = ' + '''' + cast(@Roll as nvarchar(max)) + '''')
        + iif(@Schablon is null, N'', N', @Schablon = ' + cast(@Schablon as nvarchar(max)))
        + iif(@Från_datum is null, N'', N', @Från_datum = ' + '''' + convert(nvarchar(max), @Från_datum, 121) + '''')
        + iif(@Till_datum is null, N'', N', @Till_datum = ' + '''' + convert(nvarchar(max), @Till_datum, 121) + '''')
 --       + iif(@Skapa_nytt_Àpris is null, N'', N', @Skapa_nytt_Àpris = ' + cast(@Skapa_nytt_Àpris as nvarchar(max)))
        + iif(@TjänstemanArbetare is null, N'', N', @TjänstemanArbetare = ' + cast(@TjänstemanArbetare as nvarchar(max)))
        + iif(@Àpris is null, N'', N', @Àpris = ' + cast(@Àpris as nvarchar(max)))
 --       + iif(@ResursID is null, N'', N', @ResursID = ' + '''' + cast(@ResursID as nvarchar(max)) + '''')
        + iif(@Old_Anställd is null, N'', N', @Old_Anställd = ' + cast(@Old_Anställd as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Resurser'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'




	

    -----------
    -----Från datum blir månadens första dag
    -----Till datum blir månadens sista dag
    -----------
    declare 
	    @Justerad_Från_Datum datetime = null
	    ,@Justerad_Till_Datum datetime = null

        select
	    @Justerad_Från_datum = app.GetDate(app.FirstOfMonth(app.GetDateID(@Från_datum)))
	    ,@Justerad_Till_datum = dateadd(
		    dd
		    ,-1
		    ,dateadd(
			    mm
			    ,1
			    ,app.GetDate(app.FirstOfMonth(app.GetDateID(@Till_datum)))
		    )
	    )

		if nullif(@Till_datum,'') is null
		begin
			select @Justerad_Till_datum = null
		end


		
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
    	if @EventName = 'FCObject_Updating' or @EventName = 'FCObject_Inserting'
			begin
					-------------------------------------------------------------------------------
					if ISNULL(NULLIF(@Till_datum, ''), '2099-12-31') <= @Från_datum
					begin

						set @Status = -1
						set	@Message = 'Till datum kan inte vara mindre eller lika med Från datum'
					end
					-------------------------------------------------------------------------------



					-------------------------------------------------------------------------------
					if @Anställd <> @Old_Anställd
					begin

				 
					set @Status = -1
					set @Message = 'Det är inte möjligt att byta anställd. Använd knappen "Skapa" istället för att skapa en ny rad'
					end
					-------------------------------------------------------------------------------


					-------------------------------------------------------------------------------
					--if @Skapa_nytt_Àpris = 1 and nullif(@Till_datum,'') is null
					--begin
			
					--	set	@Status = -1
					--	set	@Message = 'Till datum måste anges när du skapar ett nytt À-pris'
					--end
					-------------------------------------------------------------------------------


					-------------------------------------------------------------------------------
					--if exists (
					--	select 1
					--	from [insikt].[FCObject_Resurser]
					--	where
					--		ISNULL([IsDeleted], 0) = 0
					--		and [Property_Anställd] = @Anställd
					--		and [FCProjectID] = @ElementKey	
					--		and Property_Skapa_nytt_Apris <> 1
					--)
					--	begin					 
					--		set	@Status = -1
					--		set	@Message = 'Personen finns redan upplagd. Använd skapa nytt À-pris istället'
					--	end
					-------------------------------------------------------------------------------


					-------------------------------------------------------------------------------		
					select 
						[FCProjectID]
						,[Property_Anställd]
						,[Property_Från_Datum] = MIN([Property_Från_Datum])
						,[Property_Till_Datum] = MAX([Property_Till_Datum])
					into #ResursDatumIntervall
					from [insikt].[FCObject_Resurser]
					where
						ISNULL([IsDeleted], 0) = 0
						and [FCProjectID] = @ElementKey
						and [Property_Anställd] = @Anställd
						and [ID] <> @ID
					group by
						[FCProjectID]
						,[Property_Anställd]

			
					if exists (
						select 1
						from #ResursDatumIntervall
						where
							(
								[Property_Från_Datum] <= @Justerad_Från_Datum
								and [Property_Till_Datum] >= @Justerad_Från_Datum
							)
							or 
							(
								[Property_Från_Datum] > @Justerad_Från_Datum
							)
					) 

					begin

						set @Status = -1
						set @Message = 'Från datumet får inte överlappa eller vara mindre än tidigare rader för resursen'

					end
					-------------------------------------------------------------------------------
			end
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
			



 
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
  --      if @EventName = 'FCObject_Updating'
		--begin
			
		--	if @Anställd <> @Old_Anställd
		--	begin

				 
		--			set @Status = -1
		--			set @Message = 'Det är inte möjligt att byta anställd. Använd knappen "Skapa" istället för att skapa en ny rad'
  --          end
  --      end
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------


		 

		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
		if @EventName = 'FCObject_Deleting'
		begin
			


			--
			if exists (
				select 1
				from [insikt].[FCObject_Resurser]
				where
					[ID] = @ID
					and ISNULL([IsExternal], 0) = 1

			)
			begin

				 
					set @Status = -1
					set @Message = 'Det går inte ta bort rader som är har blivit låsta'

			end
			--


			--
			if exists (
			select 1
			from [dw].[fact_Projekt_Tidrapport]
			where
				[FCProjectID] = @ElementKey
				and [AnställdID] = @Anställd

			)
			begin

				declare @AntalÀpris int = (
					select COUNT(*) 
					from [insikt].[FCObject_Resurser]
					where
						[FCProjectID] = @ElementKey
						and [Property_Anställd] = @Anställd
						and ISNULL([IsDeleted], 0) = 0
					)

				if @AntalÀpris = 1
				begin

					 
					set	@Status = -1
						set @Message = 'Det går inte ta bort resurser från ett projekt om den personen har rapporterad tid mot projektet'

				end
			end
			--



		end
		------------------------------------------------------------------------------------------------------------------------
        ------------------------------------------------------------------------------------------------------------------------



		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
		if @EventName = 'FCObject_UnDeleting'
			begin
				select 
						[FCProjectID]
						,[Property_Anställd]
						,[Property_Från_Datum] = MIN([Property_Från_Datum])
						,[Property_Till_Datum] = MAX([Property_Till_Datum])
					into #ResursDatumIntervall2
					from [insikt].[FCObject_Resurser]
					where
						[FCProjectID] = @ElementKey
						and [Property_Anställd] = @Anställd
						--and [ID] <> 305--@ID
					group by
						[FCProjectID]
						,[Property_Anställd]

			
					if exists (
						select 1
						from #ResursDatumIntervall2
						where
							(
								[Property_Från_Datum] <= @Justerad_Från_Datum
								and [Property_Till_Datum] >= @Justerad_Från_Datum
							)
							or 
							(
								[Property_Från_Datum] > @Justerad_Från_Datum
							)
					) 

					begin

						set @Status = -1
						set @Message = 'Från datumet får inte överlappa eller vara mindre än tidigare rader för resursen'

					end
			end
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------



        ------------------------------------------------------------------------------------------------------------------------
	    ------------------------------------------------------------------------------------------------------------------------
	    if @EventName = 'FCObject_Updated' or @EventName = 'FCObject_Inserted'

            if @Justerad_Från_Datum <> @Från_datum or @Justerad_Till_Datum <> @Till_datum

		        begin
                    -- Justera från och till datum till månadsskiftet
			        update f
			        set [Property_Från_datum] = @Justerad_Från_datum
				        ,[Property_Till_datum] = @Justerad_Till_datum
			        from [insikt].[FCObject_Resurser] f
			        where
				        [ID] = @ID
                
                end
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------




		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------
		--if @EventName = 'FCObject_Inserted'
		--	declare @NextCode int
		--	,@SelectedCode int

		--	--
		--	begin

		--		select 
		--			@SelectedCode = [Property_Sekvensnummer]
		--		from 
		--			[insikt].[FCObject_Resurser]
		--		where
		--			[ID] = @ID
		
		--		if @SelectedCode is null
		--		begin

		--			select 
		--				@NextCode = ISNULL(MAX([Property_Sekvensnummer]), 0) + 1
		--			from
		--				[insikt].[FCObject_Resurser]
		--			where
		--				[FCProjectID] = @ElementKey
		--				and ISNULL([IsDeleted], 0) = 0

		--			UPDATE resurser
		--			set [Property_Sekvensnummer] = @NextCode
		--				,[Property_Ändringsnummer] = 1
		--				,[Property_Resurs_ID] = CAST(@NextCode as nvarchar(50)) + '.1'
		--			from
		--				[insikt].[FCObject_Resurser] resurser
		--			where
		--				resurser.[ID] = @ID
		--		end
		--	end
		------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------





		--if @EventName = 'FCObject_Updated'
		

		--
		--if @Skapa_nytt_Àpris = 1
		--	begin

		--		update f 
		--		set [IsExternal] = 1
		--			,[Property_Till_datum] = ISNULL([Property_Till_datum], GREATEST([Property_Från_datum], CAST(eomonth(GETDATE()) as date)))
		--		from [insikt].[FCObject_Resurser] f
		--		where
		--			[ID] = @ID

		--		insert into [insikt].[FCObject_Resurser]
		--		(
		--			[FCObjectID]
		--			,[FCProjectID]
		--			,[CreatedByUserID]
		--			,[CreatedDate]
		--			,[ModifiedByUserID]
		--			,[ModifiedDate]
		--			,[IsExternal]
		--			,[IsDeleted]
		--			,[Property_Resurs_ID]
		--			,[Property_Anställd]
		--			,[Property_Apris]
		--			,[Property_TjänstemanArbetare]
		--			,[Property_Från_datum]
		--			,[Property_Till_datum]
		--			,[Property_Skapa_nytt_Apris]
		--			,[Property_Sekvensnummer]
		--			,[Property_Ändringsnummer]
		--			,[Property_Schablon]

		--		)

		--		select
		--			[FCObjectID] = null
		--			,[FCProjectID]
		--			,[CreatedByUserID] = -1
		--			,[CreatedDate] = GETUTCDATE()
		--			,[ModifiedByUserID] = null
		--			,[ModifiedDate] = null
		--			,[IsExternal] = 0
		--			,[IsDeleted] = 0
		--			,[Property_Resurs_ID] = CAST([Property_Sekvensnummer] as nvarchar(50)) + '.' + CAST([Property_Ändringsnummer] + 1 as nvarchar(50))
		--			,[Property_Anställd]
		--			,[Property_Apris]
		--			,[Property_TjänstemanArbetare]
		--			,[Property_Från_datum] = ISNULL(DATEADD(dd, 1, [Property_Till_datum]), CAST(DATEADD(dd, 1, GETDATE()) as date))
		--			,[Property_Till_datum] = null
		--			,[Property_Skapa_nytt_Apris] = 0
		--			,[Property_Sekvensnummer]
		--			,[Property_Ändringsnummer] = [Property_Ändringsnummer] + 1
		--			,[Property_Schablon]
 	--			from [insikt].[FCObject_Resurser]
		--		where
		--			[ID] = @ID
			
		--end
		--

		--if @EventName = 'FCObject_Updated' or @EventName = 'FCObject_Inserted'
		----- Det är så sjukt mycket som händer i den här validation så jag gjorde en sån här fuling bc\triandori
		--begin
		--	exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tidrader] @FCProjectID = @Elementkey
		--end

		 -- Overkill deluxe, men hade inget bättre för mig bc\triandori
		 if exists(select top 1 1 from (
						select  [FCObjectPropertyID]
								,[HasChanged]
								,HasChangedSum = SUM(sum(cast(HasChanged as int))) over ()
						from #objectpropertyvalues f 
						where f.FCObjectPropertyID in (285,287,288,289)
						group by f.FCObjectPropertyID, f.HasChanged) s
						where s.HasChangedSum >= 1)
					begin
						exec [dbo].[ETL_FCObject_Fakturaunderlag_Underlag_Tidrader] @FCProjectID = @Elementkey
					end

		--exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
  --          ,@EventTitle = 'MATTIAS'
  --          ,@Description = @Status 

  --      --
  --      select 
		--	[FCProjectID]
		--	,[Property_Anställd]
		--	,[Property_Från_Datum] = MIN([Property_Från_Datum])
		--	,[Property_Till_Datum] = MAX([Property_Till_Datum])
		--into #ResursDatumIntervall
		--from [insikt].[FCObject_Resurser]
		--where
		--	ISNULL([IsDeleted], 0) = 0
		--	and [FCProjectID] = @ElementKey
		--	and [Property_Anställd] = @Anställd
		--	and [ID] <> @ID
		--group by
		--	[FCProjectID]
		--	,[Property_Anställd]

			
		--if exists (
		--	select 1
		--	from #ResursDatumIntervall
		--	where
		--		(
		--			[Property_Från_Datum] <= @Justerad_Från_Datum
		--			and [Property_Till_Datum] >= @Justerad_Från_Datum
		--		)
		--		or 
		--		(
		--			[Property_Från_Datum] > @Justerad_Från_Datum
		--		)
		--) 


		--begin

		--	set @Status = -1
		--	set @Message = 'Från datumet får inte överlappa eller vara mindre än tidigare rader för resursen'

  --      end
  --      ---

		-- exec app.LogEventStop @EventIDStack = @EventIDStack out

		



		exec [dbo].[ETL_FCObject_Tider_FyllfrånTidrapport] @FCProjectID = @Elementkey


		--Trigga omräkning av [dw].[fact_Projekt_Resurser]
		--insert into [dbo].[FCProject_TriggerIncUpdateEvent]
		--(
			--[FCProjectID]
		--	,[ProcessAdd_Resurser]
		--)values(@ElementKey, 1)



      
    SELECT
        Status = @Status
        ,Message = @Message
  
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
