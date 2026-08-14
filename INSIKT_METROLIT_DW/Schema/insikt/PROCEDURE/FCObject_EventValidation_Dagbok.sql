SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: Dagbok
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent 'INSIKT_METROLIT_SYS', 7
*/
CREATE procedure [insikt].[FCObject_EventValidation_Dagbok]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@Vecka int = NULL
    ,@Datum int = NULL
    ,@Temp int = NULL
    --,@Temp_EM int = NULL
    ,@Väder int = NULL
    --,@Väder_EM int = NULL
    ,@Tid int = NULL
    --,@Tid_EM int = NULL
	,@Vind int = NULL
    ,@Godkänd bit = NULL
    ,@Godkänd_Datum int = NULL
    ,@Godkänd_Av int = NULL
	,@Kopiera_från_fg_dag bit = NULL
	,@Old_Kopiera_från_fg_dag bit = NULL
	,@Notering nvarchar(3000) = NULL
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
        + iif(@Vecka is null, N'', N', @Vecka = ' + cast(@Vecka as nvarchar(max)))
        + iif(@Datum is null, N'', N', @Datum = ' + cast(@Datum as nvarchar(max)))
        + iif(@Godkänd is null, N'', N', @Godkänd = ' + cast(@Godkänd as nvarchar(max)))
        + iif(@Godkänd_Datum is null, N'', N', @Godkänd_Datum = ' + cast(@Godkänd_Datum as nvarchar(max)))
        + iif(@Temp is null, N'', N', @Temp = ' + cast(@Temp as nvarchar(max)))
		--+ iif(@Temp_EM is null, N'', N', @Temp_FM = ' + cast(@Temp_EM as nvarchar(max)))
		+ iif(@Väder is null, N'', N', @Väder = ' + cast(@Väder as nvarchar(max)))
		--+ iif(@Väder_EM is null, N'', N', @Väder_EM = ' + cast(@Väder_EM as nvarchar(max)))
		+ iif(@Tid is null, N'', N', @Tid = ' + cast(@Tid as nvarchar(max)))
		+ iif(@Vind is null, N'', N', @Vind = ' + cast(@Vind as nvarchar(max)))
		--+ iif(@Tid_EM is null, N'', N', @Tid_EM = ' + cast(@Tid_EM as nvarchar(max)))
		+ iif(@Kopiera_från_fg_dag is null, N'', N', @Kopiera_från_fg_dag = ' + cast(@Kopiera_från_fg_dag as nvarchar(max)))
		+ iif(@Old_Kopiera_från_fg_dag is null, N'', N', @Old_Kopiera_från_fg_dag = ' + cast(@Old_Kopiera_från_fg_dag as nvarchar(max)))
		+ iif(@Notering is null, N'', N', @Notering = ' + '''' + cast(@Notering as nvarchar(max)) + '''')

    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'Dagbok'
            ,@Description = @LogDescription
  
    declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'
  
      
    if @EventName like '%ing'
    begin
     

		
		if @EventName = 'FCObject_Inserting'
		begin

			if exists 
			(
				select 1
				from [insikt].[FCObject_Dagbok]
				where 
					[FCProjectID] =  @ElementKey
					and [Property_Datum] = @Datum
			)
			begin
				select
					@Status = -1
					,@Message = 'Datumet du försöker skapa finns redan upplagt (Den kan vara avaktiverad)'

			end

		end

     

		if @EventName = 'FCObject_Updating'
		begin

            if exists 
			(
				select 1
				from [insikt].[FCObject_Dagbok]
				where 
                    (
                        [ID] <> @ID
                        or @ID is null
                    )
                    and [FCProjectID] =  @ElementKey
                    and [Property_Datum] = @Datum
			)
			begin
				select
					@Status = -1
					,@Message = 'Datumet du försöker skapa finns redan upplagt (Den kan vara avaktiverad)'

			end

			if @Kopiera_från_fg_dag = 1 and ISNULL(@Old_Kopiera_från_fg_dag, 0) = 0
			begin

				select
					@Status = 0
					,@Message = 'Är du säker på att du vill kopiera från föregående dag? Befintliga händelser och närvaron kommer att raderas'

			end

		end

    end

    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

		if @Godkänd = 1
		begin

			UPDATE dagbok
			set  [Property_Godkänd_Av] = dagbok.[ModifiedByUserID]
				,[Property_Godkänd_Datum] = [app].[GetDateID](dagbok.[ModifiedDate] AT TIME ZONE 'UTC' AT TIME ZONE 'Central European Standard Time')
				,[Property_Godkänd_Tid] = (DATEPART(hour, dagbok.[ModifiedDate] AT TIME ZONE 'UTC' AT TIME ZONE 'Central European Standard Time') * 3600) + (DATEPART(minute, dagbok.[ModifiedDate] AT TIME ZONE 'UTC' AT TIME ZONE 'Central European Standard Time') * 60) + DATEPART(second, dagbok.[ModifiedDate] AT TIME ZONE 'UTC' AT TIME ZONE 'Central European Standard Time' )
				,[IsExternal] = 1
			from [insikt].[FCObject_Dagbok] dagbok
			where
				[ID] = @ID

			UPDATE närvaro
			set [IsExternal] = 1
			from [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka] närvaro
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum

			UPDATE händelser
			set [IsExternal] = 1
			from [insikt].[FCObject_Dagbok_Händelser] händelser
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum	 
				 
			UPDATE Noteringar
			set [IsExternal] = 1
			from [insikt].[FCObject_Dagbok_övriga_noteringar] Noteringar
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum
		end

		if @Godkänd = 0
		begin

			UPDATE dagbok
			set  [Property_Godkänd_Av] = null
				,[Property_Godkänd_Datum] = null
				,[Property_Godkänd_Tid] = null
				,[IsExternal] = 0
			from [insikt].[FCObject_Dagbok] dagbok
			where
				[ID] = @ID

			UPDATE närvaro
			set [IsExternal] = 0
			from [insikt].[FCObject_Dagbok_Närvaro_Arbetsstyrka] närvaro
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum

			UPDATE händelser
			set [IsExternal] = 0
			from [insikt].[FCObject_Dagbok_Händelser] händelser
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum

			UPDATE Noteringar
			set [IsExternal] = 0
			from [insikt].[FCObject_Dagbok_övriga_noteringar] Noteringar
			where
				[FCProjectID] = @ElementKey
				and [Property_Datum] = @Datum
		

	
    end
	
        if @EventName = 'FCObject_Inserted'
		begin

            if exists (
                select 
                    1
                from 
                    #objectPropertyValues 
                where 
                    FCObjectPropertyID = 438 -- Kopiera Dag
                    and HasChanged = 1
            )
            begin
                exec [dbo].[ETL_FCObject_Dagbok_KopieraFrånFöregåendeDag]
                    @ObjectReferenceID = @ID
            end


			if ISNULL(@Kopiera_från_fg_dag, 0) = 1
			begin
				
				exec [dbo].[ETL_FCObject_Dagbok_KopieraFrånFöregåendeDag]
					@ObjectReferenceID = @ID

				update dagbok
				set [Property_Kopiera_från_fg_dag] = 0
				from [insikt].[FCObject_Dagbok] dagbok
				where
					[ID] = @ID

			end

		end


		if @EventName = 'FCObject_Updated'
		begin
            
            if exists (
                select 
                    1
                from 
                    #objectPropertyValues 
                where 
                    FCObjectPropertyID = 438 -- Kopiera Dag
                    and HasChanged = 1
            )
            begin
                exec [dbo].[ETL_FCObject_Dagbok_KopieraFrånFöregåendeDag]
                    @ObjectReferenceID = @ID
            end

			if ISNULL(@Kopiera_från_fg_dag, 0) = 1 and ISNULL(@Old_Kopiera_från_fg_dag, 0) = 0
			begin
				
				exec [dbo].[ETL_FCObject_Dagbok_KopieraFrånFöregåendeDag]
					@ObjectReferenceID = @ID

				update dagbok
				set [Property_Kopiera_från_fg_dag] = 0
				from [insikt].[FCObject_Dagbok] dagbok
				where
					[ID] = @ID
			end
		end

		
	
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
