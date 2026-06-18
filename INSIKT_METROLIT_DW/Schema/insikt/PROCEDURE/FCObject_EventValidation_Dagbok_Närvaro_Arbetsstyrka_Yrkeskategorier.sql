SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Dagbok (Närvaro arbetsstyrka yrkeskategorier)
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 8
*/
create procedure [insikt].[FCObject_EventValidation_Dagbok_Närvaro_Arbetsstyrka_Yrkeskategorier]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Nr int = NULL
    ,@Yrkeskategori nvarchar(3000) = NULL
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
        + iif(@Nr is null, N'', N', @Nr = ' + cast(@Nr as nvarchar(max)))
        + iif(@Yrkeskategori is null, N'', N', @Yrkeskategori = ' + '''' + cast(@Yrkeskategori as nvarchar(max)) + '''')
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Dagbok_Närvaro_Arbetsstyrka_Yrkeskategorier'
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
		if exists
		(          
			select 1
			from
				dbo.FCObject_Dagbok_(Närvaro_arbetsstyrka_yrkeskategorier)_View
			where
				<Kolumn som anses vara primärnyckel> = @<Kolumn som anses vara primärnyckel>
				and FCObjectID <> @FCObjectID
		)
			select
					@Status = -1
				,@Message = 'Kombinationen finns redan (den kan vara avaktiverad).'
		*/
	end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

		declare @NextCode int
				,@SelectedCode int

		select 
		    @SelectedCode = [Property_Nr]
		from 
		    [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier]
		where
		    [ID] = @ID
		
		if @SelectedCode is null
		begin

			select 
				@NextCode = ISNULL(MAX(TRY_CAST([Property_Nr] as int)) + 1, 1)
		    from
		        [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka_Yrkeskategorier]

			UPDATE yrkeskategorier
		    set [Property_Nr] = @NextCode
		    from
		        [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier] yrkeskategorier
		    where
				yrkeskategorier.[ID] = @ID
		end

		exec [dbo].[ETL_DimensionPart_DagbokYrkeskategori]
			@ParentEventID = @ParentEventID
    end
      
  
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
