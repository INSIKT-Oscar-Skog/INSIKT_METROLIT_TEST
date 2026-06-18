SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Närvaro Arbetsstyrka
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 12
*/
CREATE procedure [insikt].[FCObject_EventValidation_Dagbok_Närvaro_Arbetsstyrka]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Datum int = NULL
    ,@Leverantör nvarchar(3000) = NULL
    ,@Yrkeskategori int = NULL
    ,@ÄTA int = NULL
    ,@UESE_h int = NULL
    ,@Egen_h int = NULL
    ,@UESE_st int = NULL
    ,@Egen_st int = NULL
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
        + iif(@Leverantör is null, N'', N', @Leverantör = ' + '''' + cast(@Leverantör as nvarchar(max)) + '''')
        + iif(@Yrkeskategori is null, N'', N', @Yrkeskategori = ' + cast(@Yrkeskategori as nvarchar(max)))
        + iif(@ÄTA is null, N'', N', @ÄTA = ' + cast(@ÄTA as nvarchar(max)))
        + iif(@UESE_h is null, N'', N', @UESEh = ' + cast(@UESE_h as nvarchar(max)))
        + iif(@Egen_h is null, N'', N', @Egenh = ' + cast(@Egen_h as nvarchar(max)))
        + iif(@UESE_st is null, N'', N', @UESEst = ' + cast(@UESE_st as nvarchar(max)))
        + iif(@Egen_st is null, N'', N', @Egenst = ' + cast(@Egen_st as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Dagbok Närvaro_Arbetsstyrka'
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
 
		/*
		--
		-- Verifiera så att dubletter inte finns
		--
		*/

		if @EventName = 'FCObject_Inserting'
		begin

			if exists
			(
				select
					1
				from [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka]
				where
					[Property_Datum] = @Datum
					and [Property_Leverantör] = @Leverantör
					and [Property_Yrkeskategori] = @Yrkeskategori
					and [Property_ÄTA] = @ÄTA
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
				from [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka]
				where
					[ID] <> @ID
					and [Property_Datum] = @Datum
					and [Property_Leverantör] = @Leverantör
					and [Property_Yrkeskategori] = @Yrkeskategori
					and [Property_ÄTA] = @ÄTA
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
