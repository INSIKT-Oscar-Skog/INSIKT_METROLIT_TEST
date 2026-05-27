


--
-- Eventhantering för FCObject: ÄTA-Be
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent INSIKT_METROLIT_SYS, 2
*/

CREATE procedure [insikt].[FCObject_EventValidation_ÄTA_Be]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
	,@FCObjectTypeID int = NULL
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Nr int = NULL
    ,@Namn nvarchar(3000) = NULL
    ,@Beskrivning nvarchar(3000) = NULL
    ,@Aviserat_datum datetime = NULL
    ,@Besked_senast datetime = NULL
    ,@Besked_erhållet datetime = NULL
    ,@Status nvarchar(3000) = NULL
    ,@Nettosumma int = NULL
    ,@Arvode float = NULL
    ,@Debiterbart_belopp int = NULL
    ,@Utfall int = NULL
    ,@I_prognos bit = NULL
    ,@Old_Nr int = NULL
    ,@Old_Namn nvarchar(3000) = NULL
    ,@Old_Beskrivning nvarchar(3000) = NULL
    ,@Old_Aviserat_datum datetime = NULL
    ,@Old_Besked_senast datetime = NULL
    ,@Old_Besked_erhållet datetime = NULL
    ,@Old_Status nvarchar(3000) = NULL
    ,@Old_Nettosumma int = NULL
    ,@Old_Arvode float = NULL
    ,@Old_Debiterbart_belopp int = NULL
    ,@Old_Utfall int = NULL
    ,@Old_I_prognos bit = NULL
	,@ParentEventID int = null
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
		+ iif(@FCObjectTypeID is null, N'', N', @FCObjectTypeID = ' + cast(@FCObjectTypeID as nvarchar(max)))
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Nr is null, N'', N', @Nr = ' + cast(@Nr as nvarchar(max)))
        + iif(@Namn is null, N'', N', @Namn = ' + '''' + cast(@Namn as nvarchar(max)) + '''')
        + iif(@Beskrivning is null, N'', N', @Beskrivning = ' + '''' + cast(@Beskrivning as nvarchar(max)) + '''')
        + iif(@Aviserat_datum is null, N'', N', @Aviserat_datum = ' + '''' + convert(nvarchar(max), @Aviserat_datum, 121) + '''')
        + iif(@Besked_senast is null, N'', N', @Besked_senast = ' + '''' + convert(nvarchar(max), @Besked_senast, 121) + '''')
        + iif(@Besked_erhållet is null, N'', N', @Besked_erhållet = ' + '''' + convert(nvarchar(max), @Besked_erhållet, 121) + '''')
        + iif(@Status is null, N'', N', @Status = ' + '''' + cast(@Status as nvarchar(max)) + '''')
        + iif(@Nettosumma is null, N'', N', @Nettosumma = ' + cast(@Nettosumma as nvarchar(max)))
        + iif(@Arvode is null, N'', N', @Arvode = ' + cast(@Arvode as nvarchar(max)))
        + iif(@Debiterbart_belopp is null, N'', N', @Debiterbart_belopp = ' + cast(@Debiterbart_belopp as nvarchar(max)))
        + iif(@Utfall is null, N'', N', @Utfall = ' + cast(@Utfall as nvarchar(max)))
        + iif(@I_prognos is null, N'', N', @I_prognos = ' + cast(@I_prognos as nvarchar(max)))
        + iif(@Old_Nr is null, N'', N', @Old_Nr = ' + cast(@Old_Nr as nvarchar(max)))
        + iif(@Old_Namn is null, N'', N', @Old_Namn = ' + '''' + cast(@Old_Namn as nvarchar(max)) + '''')
        + iif(@Old_Beskrivning is null, N'', N', @Old_Beskrivning = ' + '''' + cast(@Old_Beskrivning as nvarchar(max)) + '''')
        + iif(@Old_Aviserat_datum is null, N'', N', @Old_Aviserat_datum = ' + '''' + convert(nvarchar(max), @Old_Aviserat_datum, 121) + '''')
        + iif(@Old_Besked_senast is null, N'', N', @Old_Besked_senast = ' + '''' + convert(nvarchar(max), @Old_Besked_senast, 121) + '''')
        + iif(@Old_Besked_erhållet is null, N'', N', @Old_Besked_erhållet = ' + '''' + convert(nvarchar(max), @Old_Besked_erhållet, 121) + '''')
        + iif(@Old_Status is null, N'', N', @Old_Status = ' + '''' + cast(@Old_Status as nvarchar(max)) + '''')
        + iif(@Old_Nettosumma is null, N'', N', @Old_Nettosumma = ' + cast(@Old_Nettosumma as nvarchar(max)))
        + iif(@Old_Arvode is null, N'', N', @Old_Arvode = ' + cast(@Old_Arvode as nvarchar(max)))
        + iif(@Old_Debiterbart_belopp is null, N'', N', @Old_Debiterbart_belopp = ' + cast(@Old_Debiterbart_belopp as nvarchar(max)))
        + iif(@Old_Utfall is null, N'', N', @Old_Utfall = ' + cast(@Old_Utfall as nvarchar(max)))
        + iif(@Old_I_prognos is null, N'', N', @Old_I_prognos = ' + cast(@Old_I_prognos as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ÄTA'
            ,@Description = @LogDescription
  
    declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = 'OK'

	declare @ObjectReferenceID int

	select
		@ObjectReferenceID = @ID
      
	if @EventName like '%ing'
	begin
	    --
	    -- Chaging
	    --
	    print 'FCObject is about to be changed (or created)'
	
	   
	end
	else if @EventName like '%ed'
	begin
		--
		-- Changed
		--
		
		declare @NextCode int
				,@SelectedCode int

		select 
		    @SelectedCode = [Property_Nr]
		from 
		    [insikt].[FCObject_ÄTA]
		where
		    [ID] = @ObjectReferenceID
		
		if @SelectedCode is null
		begin

			select 
				@NextCode = ISNULL(MAX(TRY_CAST([Property_Nr] as int)) + 1, 1)
		    from
		        [insikt].[FCObject_ÄTA]
		    where
		        [FCProjectID] = @ElementKey 
				and [FCVersionID] = @FCVersionID      

			UPDATE äta
		    set [Property_Nr] = @NextCode
		    from
		        [insikt].[FCObject_ÄTA] äta
		    where
				äta.[ID] = @ObjectReferenceID
		end

		if ISNULL(@Arvode, 0) <> ISNULL(@Old_Arvode, 0)
		begin

			exec [dbo].[ETL_FCObject_ÄTA-rader]
				@ParentEventID = @ParentEventID
				,@ParentObjectReferenceID = @ObjectReferenceID
			
			exec [dbo].[ETL_FCObject_ÄTA]
				@ParentEventID = @ParentEventID
				,@ObjectReferenceID = @ObjectReferenceID

		end


		if @I_prognos <> @Old_I_prognos
		begin
			drop table if exists insikt._factProjektÄtaVar
			select
				CurrentIPrognos = @I_prognos
				,OldIPrognos = @Old_I_prognos
			into
				insikt._factProjektÄtaVar


			exec [dbo].[ETL_fact_projekt_Äta]
			@Type = 'IncUpdate'
			,@ObjectREferenceID = @ObjectReferenceID
		end
		
		-- Om Status ändrats till Godkänd
		if @Status = 1 and @Old_Status <> 1
		begin

		    -- Sätt external på huvudäta och alla barn
			UPDATE äta
		    set [isExternal] = 1
		    from
		        [insikt].[FCObject_ÄTA] äta
		    where 
		        äta.[ID] = @ObjectReferenceID 

			UPDATE ätaRader
		    set [isExternal] = 1
		    from
		        [insikt].[FCObject_ÄTA_rader] ätaRader
					inner join [insikt].[FCObject_ÄTA] äta on 
						äta.[ID] = ätaRader.[Property_ÄTA]
		    where 
		        äta.[ID] = @ObjectReferenceID
		        
		end
		
		-- Om Status ändrats från Godkänd till annat
		if @Status <> 1 and @Old_Status = 1
		begin
		    -- Slå av external på huvudäta och alla barn som inte är kopior från UE ÄTA
		
			UPDATE äta
		    set	[isExternal] = 0
		    from
		        [insikt].[FCObject_ÄTA] äta
		    where
		        äta.[ID] = @ObjectReferenceID 

			UPDATE ätaRader
		    set	[isExternal] = 0
		    from
		        [insikt].[FCObject_ÄTA_rader] ätaRader
					inner join [insikt].[FCObject_ÄTA] äta on 
						äta.[ID] = ätaRader.[Property_ÄTA]
		    where
		        äta.[ID] = @ObjectReferenceID 

		end

			
		print 'FCObject is changed (or created)'
	
	end
       
    select
        Status = @EventStatus
        ,Message = @EventMessage
  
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
  


