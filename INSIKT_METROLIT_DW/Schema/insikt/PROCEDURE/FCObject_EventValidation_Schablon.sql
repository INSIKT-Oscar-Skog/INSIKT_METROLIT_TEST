SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--
-- Eventhantering för FCObject: Schablon
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent '[INSIKT_METROLIT_SYS]', 30
*/
CREATE procedure [insikt].[FCObject_EventValidation_Schablon]
(
    @ID int
    ,@EventName nvarchar(50)
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Roll nvarchar(3000) = NULL
    ,@Schablon float = NULL
    ,@Från_datum datetime = NULL
    ,@Till_datum datetime = NULL
    ,@Skapa_ny_schablon bit = NULL
    ,@SchablonID nvarchar(3000) = NULL,@ParentEventID int = null
    ,@Old_Roll int = null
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
        + iif(@Roll is null, N'', N', @Roll = ' + '''' + cast(@Roll as nvarchar(max)) + '''')
        + iif(@Schablon is null, N'', N', @Schablon = ' + cast(@Schablon as nvarchar(max)))
        + iif(@Från_datum is null, N'', N', @Från_datum = ' + '''' + convert(nvarchar(max), @Från_datum, 121) + '''')
        + iif(@Till_datum is null, N'', N', @Till_datum = ' + '''' + convert(nvarchar(max), @Till_datum, 121) + '''')
        + iif(@Skapa_ny_schablon is null, N'', N', @Skapa_ny_schablon = ' + cast(@Skapa_ny_schablon as nvarchar(max)))
        + iif(@SchablonID is null, N'', N', @SchablonID = ' + '''' + cast(@SchablonID as nvarchar(max)) + '''')
        + iif(@Old_Roll is null, N'', N', @Old_Roll = ' + cast(@Old_Roll as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Schablon'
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



    	-----------------------------------------

    	if @EventName = 'FCObject_Updating' or @EventName = 'FCObject_Inserting'

		--
        if ISNULL(NULLIF(@Till_datum, ''), '2099-12-31') <= @Från_datum
		begin

			select 
				@Status = -1
				,@Message = 'Till datum kan inte vara mindre eller lika med Från datum'
        end
        --


		--
		if @Skapa_ny_schablon = 1 and nullif(@Till_datum,'') is null
		begin
			select
				@Status = -1,
				@Message = 'Till datum måste anges när du skapar en ny schablon'
		end
		--



        -----------------------------------------

    	if @EventName = 'FCObject_Inserting'
	    begin

		    if exists (
			    select 1
			    from [insikt].[FCObject_Schablon]
			    where
				    ISNULL([IsDeleted], 0) = 0
				    and [Property_Roll] = @Roll
		    )
		    begin

			    select 
				    @Status = -1
				    ,@Message = 'Rollen finns redan upplagd. Använd skapa ny schablon istället'

		    end
        end


        --------------------------------------


        
        if @EventName = 'FCObject_Updating'

        --
		begin
			
			if @Roll <> @Old_Roll
			begin

				select 
					@Status = -1
					,@Message = 'Det är inte möjligt att byta roll. Använd knappen "Skapa" eller checkboxen "Skapa ett ny schablon"'
            end
        end
        --

        --
       	if @Skapa_ny_schablon = 1 and (ISNULL(@Schablon, 0) = 0)
			begin

				select 
					@Status = -1
					,@Message = 'Schablon måste ha ett värde för att få skapa en ny schablon'

		end
        --

       --
        select 
			[Property_Roll]
			,[Property_Från_Datum] = MIN([Property_Från_Datum])
			,[Property_Till_Datum] = MAX([Property_Till_Datum])
		into #RollDatumIntervall
		from [insikt].[FCObject_Schablon]
		where
			ISNULL([IsDeleted], 0) = 0
			and [Property_Roll] = @Roll
			and [ID] <> @ID
		group by
			[Property_Roll]

			
		if exists (
			select 1
			from #RollDatumIntervall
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

			select 
				@Status = -1
				,@Message = 'Från datumet får inte överlappa eller vara mindre än tidigare rader för rollen'
        end
        ---

        ---------------------------------
		if @EventName = 'FCObject_Deleting'
		begin
			


			--
			if exists (
				select 1
				from [insikt].[FCObject_Schablon]
				where
					[ID] = @ID
					and ISNULL([IsExternal], 0) = 1

			)
			begin

				select 
					@Status = -1
					,@Message = 'Det går inte ta bort rader som har blivit låsta'

			end
			--
		end






        ---------------------------------------

        if @EventName = 'FCObject_Updated' or @EventName = 'FCObject_Inserted'

            if @Justerad_Från_Datum <> @Från_datum or @Justerad_Till_Datum <> @Till_datum

		        begin
                    -- Justera från och till datum till månadsskiftet
			        update f
			        set [Property_Från_datum] = @Justerad_Från_datum
				        ,[Property_Till_datum] = @Justerad_Till_datum
			        from [insikt].[FCObject_Schablon] f
			        where
				        [ID] = @ID
                
                end
        

		----------------------------------------


        if @EventName = 'FCObject_Inserted'
			declare @NextCode int
			,@SelectedCode int

			--
			begin

				select 
					@SelectedCode = [Property_Sekvensnummer]
				from 
					[insikt].[FCObject_Schablon]
				where
					[ID] = @ID
		
				if @SelectedCode is null
				begin

					select 
						@NextCode = ISNULL(MAX([Property_Sekvensnummer]), 0) + 1
					from
						[insikt].[FCObject_Schablon]
					where
						ISNULL([IsDeleted], 0) = 0

					UPDATE schablon
					set [Property_Sekvensnummer] = @NextCode
						,[Property_Ändringsnummer] = 1
						,[Property_Schablon_ID] = CAST(@NextCode as nvarchar(50)) + '.1'
					from
						[insikt].[FCObject_Schablon] schablon
					where
						Schablon.[ID] = @ID
				end
			end
			--
	






	------------------------------------------------
		if @EventName = 'FCObject_Updated'
		

		--
		if @Skapa_ny_schablon = 1
			begin

				update f 
				set [IsExternal] = 1
					,[Property_Till_datum] = ISNULL([Property_Till_datum], GREATEST([Property_Från_datum], CAST(eomonth(GETDATE()) as date)))
				from [insikt].[FCObject_Schablon] f
				where
					[ID] = @ID

				insert into [insikt].[FCObject_Schablon]
				(
					[FCObjectID]
					,[CreatedByUserID]
					,[CreatedDate]
					,[ModifiedByUserID]
					,[ModifiedDate]
					,[IsExternal]
					,[IsDeleted]
					,[Property_Schablon_ID]
					,[Property_Roll]
					,[Property_Schablon]
					,[Property_Från_datum]
					,[Property_Till_datum]
					,[Property_Skapa_ny_schablon]
					,[Property_Sekvensnummer]
					,[Property_Ändringsnummer]

				)

				select
					[FCObjectID] = null
					,[CreatedByUserID] = -1
					,[CreatedDate] = GETUTCDATE()
					,[ModifiedByUserID] = null
					,[ModifiedDate] = null
					,[IsExternal] = 0
					,[IsDeleted] = 0
					,[Property_Schablon_ID] = CAST([Property_Sekvensnummer] as nvarchar(50)) + '.' + CAST([Property_Ändringsnummer] + 1 as nvarchar(50))
					,[Property_Roll]
					,[Property_Schablon]
					,[Property_Från_datum] = ISNULL(DATEADD(dd, 1, [Property_Till_datum]), CAST(DATEADD(dd, 1, GETDATE()) as date))
					,[Property_Till_datum] = null
					,[Property_Skapa_ny_schablon] = 0
					,[Property_Sekvensnummer]
					,[Property_Ändringsnummer] = [Property_Ändringsnummer] + 1
 				from [insikt].[FCObject_Schablon]
				where
					[ID] = @ID
			
		end
		--

      
  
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
