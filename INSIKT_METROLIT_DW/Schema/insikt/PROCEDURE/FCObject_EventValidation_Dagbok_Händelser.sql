SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Händelser
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 13
*/
CREATE procedure [insikt].[FCObject_EventValidation_Dagbok_Händelser]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Datum int = NULL
    ,@Vad int = NULL
    ,@Vem int = NULL
	,@Vem_till int = null 
	,@Äta_nr int = null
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
        + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + cast(@FCVersionID as nvarchar(max)))
        + iif(@ElementKey is null, N'', N', @ElementKey = ''' + cast(@ElementKey as nvarchar(max))) + ''''
        + iif(@UserID is null, N'', N', @UserID = ' + cast(@UserID as nvarchar(max)))
        + iif(@Datum is null, N'', N', @Datum = ' + cast(@Datum as nvarchar(max)))
        + iif(@Vad is null, N'', N', @Vad = ' + cast(@Vad as nvarchar(max)))
        + iif(@Vem is null, N'', N', @Vem = ' + cast(@Vem as nvarchar(max)))
		+ iif(@Vem_till is null, N'', N', @Vem_Till = ' + cast(@Vem_Till as nvarchar(max)))
		+ iif(@ÄTA_nr is null, N'', N', @ÄTA_nr = ' + cast(@ÄTA_nr as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Dagbok_Händelser'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'
  
      
    if @EventName like '%ing'
    begin
        --
        -- Chaging
        --
        print 'FCObject is about to be changed (or created)'

		if @EventName = 'FCObject_Inserting'
		begin

			if exists
			(
				select
					1
				 from [insikt].[FCObject_Dagbok_Händelser]
				where
					[Property_Datum] = @Datum
					and [FCProjectID] = @ElementKey
					and [Property_Vad] = @Vad
					and [Property_Vem] = @Vem
					and [Property_Vem_Till] = @Vem_Till
					and [Property_ÄTA_nr] = @ÄTA_nr
					
			)
			begin
			
				select @Status = -1
						,@Message = 'Kombinationen finns redan (den kan vara avaktiverad).'

			end

		end

		if @EventName = 'FCObject_Updating'
		begin

			if exists
			(
				select
					1
				from [insikt].[FCObject_Dagbok_Händelser]
				where
					[ID] <> @ID
					and [Property_Datum] = @Datum
					and [FCProjectID] = @ElementKey
					and [Property_Vad] = @Vad
					and [Property_Vem] = @Vem
					and [Property_Vem_Till] = @Vem_Till
					and [Property_ÄTA_nr] = @ÄTA_nr
					
			)
			begin
			
				select @Status = -1
						,@Message = 'Kombinationen finns redan (den kan vara avaktiverad).'

			end

		end
 
   
  		if exists
		(
			select
				1
			from [insikt].[FCObject_Dagbok]
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum
				and [Property_Godkänd] = 1
		)
		begin
			
			select
				@Status = -1
				,@Message = 'Dagen du försöker lägga till/redigera är redan godkänd. Bocka ur chechkboxen Godkänd om du vill lägga till/redigera närvaron'

		end

    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'
    end
      
  
    select
        [Status] = @Status
        ,[Message] = @Message
  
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
