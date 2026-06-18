SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



--
-- Eventhantering för FCObject: ÄTA-rader Be
--
  
-- Stubbkod för denna procedur är genererad via:
/*
exec app.Support_Generate_FCObjectEvent INSIKT_METROLIT_SYS, 3
*/
CREATE procedure [insikt].[FCObject_EventValidation_ÄTA_rader]
(
    @EventName nvarchar(50)
	,@ID int
    ,@FCObjectID int
	,@FCObjectTypeID int = NULL
    ,@FCVersionID int = NULL
    ,@ElementKey nvarchar(50) = NULL
    ,@UserID int = NULL
    ,@ÄTA int = NULL
    ,@Namn nvarchar(3000) = NULL
    ,@Beskrivning nvarchar(3000) = NULL
    ,@Konto int = NULL
    ,@Enhet nvarchar(3000) = NULL
    ,@Antal int = NULL
    ,@Enhetspris int = NULL
	,@Arvode int = NULL
    ,@Nettosumma int = NULL
    ,@Debiterbart_belopp int = NULL
    ,@Old_ÄTA int = NULL
    ,@Old_Namn nvarchar(3000) = NULL
    ,@Old_Beskrivning nvarchar(3000) = NULL
    ,@Old_Konto int = NULL
    ,@Old_Enhet nvarchar(3000) = NULL
    ,@Old_Antal int = NULL
    ,@Old_Enhetspris int = NULL
	,@Old_Arvode int = NULL
    ,@Old_Nettosumma int = NULL
    ,@Old_Debiterbart_belopp int = NULL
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
        + iif(@ÄTA is null, N'', N', @ÄTA = ' + cast(@ÄTA as nvarchar(max)))
        + iif(@Namn is null, N'', N', @Namn = ' + '''' + cast(@Namn as nvarchar(max)) + '''')
        + iif(@Beskrivning is null, N'', N', @Beskrivning = ' + '''' + cast(@Beskrivning as nvarchar(max)) + '''')
        + iif(@Konto is null, N'', N', @Konto = ' + cast(@Konto as nvarchar(max)))
        + iif(@Enhet is null, N'', N', @Enhet = ' + '''' + cast(@Enhet as nvarchar(max)) + '''')
        + iif(@Antal is null, N'', N', @Antal = ' + cast(@Antal as nvarchar(max)))
        + iif(@Enhetspris is null, N'', N', @Enhetspris = ' + cast(@Enhetspris as nvarchar(max)))
		+ iif(@Arvode is null, N'', N', @Arvode = ' + cast(@Arvode as nvarchar(max)))
        + iif(@Nettosumma is null, N'', N', @Nettosumma = ' + cast(@Nettosumma as nvarchar(max)))
        + iif(@Debiterbart_belopp is null, N'', N', @Debiterbart_belopp = ' + cast(@Debiterbart_belopp as nvarchar(max)))
        + iif(@Old_ÄTA is null, N'', N', @Old_ÄTA = ' + cast(@Old_ÄTA as nvarchar(max)))
        + iif(@Old_Namn is null, N'', N', @Old_Namn = ' + '''' + cast(@Old_Namn as nvarchar(max)) + '''')
        + iif(@Old_Beskrivning is null, N'', N', @Old_Beskrivning = ' + '''' + cast(@Old_Beskrivning as nvarchar(max)) + '''')
        + iif(@Old_Konto is null, N'', N', @Old_Konto = ' + cast(@Old_Konto as nvarchar(max)))
        + iif(@Old_Enhet is null, N'', N', @Old_Enhet = ' + '''' + cast(@Old_Enhet as nvarchar(max)) + '''')
        + iif(@Old_Antal is null, N'', N', @Old_Antal = ' + cast(@Old_Antal as nvarchar(max)))
        + iif(@Old_Enhetspris is null, N'', N', @Old_Enhetspris = ' + cast(@Old_Enhetspris as nvarchar(max)))
		+ iif(@Old_Arvode is null, N'', N', @Old_Arvode = ' + cast(@Old_Arvode as nvarchar(max)))
        + iif(@Old_Nettosumma is null, N'', N', @Old_Nettosumma = ' + cast(@Old_Nettosumma as nvarchar(max)))
        + iif(@Old_Debiterbart_belopp is null, N'', N', @Old_Debiterbart_belopp = ' + cast(@Old_Debiterbart_belopp as nvarchar(max)))
  
    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'ÄTA-rader'
            ,@Description = @LogDescription
  
    declare
        @EventStatus int = 1
        ,@EventMessage nvarchar(max) = ''

			
	declare @ObjectReferenceID int = @ID
			,@ParentObjectReferenceID int = @ÄTA
			,@OldParentObjectReferenceID int = @Old_ÄTA
  
	
	if @EventName like '%ing%'
	begin
		if exists(select 1 from insikt.FCObject_äta where ID = @ÄTA and IsReadOnly = 1)
		begin
			declare @parentÄta nvarchar(25) = (select Property_Nr from insikt.FCObject_äta where ID = @ÄTA)
			select 
				@EventStatus = -1
				,@EventMessage = 'Det går inte att förändra befintliga eller skapa nya rader för ÄTA: ' + @parentÄta + '. Då den är låst'
		end

	end

	if @EventName = 'FCObject_Deleting'
	begin

		--
		-- Deleting
		--

		--Kollar ifall ÄTA raderna är inlänkade rader från UE
		if exists 
		(

			select 
				1
			from 
				[insikt].[FCObject_ÄTA_rader] f
			where
				[ID] = @ObjectReferenceID
				and f.[IsExternal] = 1
		)
		begin
		
			select 
				@EventStatus = -1
				,@EventMessage = 'ÄTA rader som kommer från UE får endast tas bort från ÄTA-UE'

		end

	end
	else if @EventName = 'FCObject_UnDeleting'
	begin

		--Kollar ifall huvudätan är flaggad som borttagen
		if exists 
		(

			select 
				1
			from 
				[insikt].[FCObject_ÄTA] äta
			where
				äta.[IsDeleted] = 1
				and äta.[ID] = @ParentObjectReferenceID
		)
		begin
		
			select 
				@EventStatus = -1
				,@EventMessage = 'ÄTA-raden som du försöker återaktivera är kopplad till en ÄTA som är borttagen'

		end
	
	end 
	else if @EventName like '%ed'
    begin

		--
		-- Changed
		--  

		exec [dbo].[ETL_FCObject_ÄTA-rader]
			@ParentEventID = @ParentEventID
			,@ObjectReferenceID = @ObjectReferenceID
		
		exec [dbo].[ETL_FCObject_ÄTA]
			@ParentEventID = @ParentEventID
			,@ObjectReferenceID = @ParentObjectReferenceID

		exec [dbo].[ETL_fact_projekt_Äta]
			@Type = 'IncUpdate'
			,@ObjectREferenceID = @ParentObjectReferenceID

		if isnull(@ÄTA,0) <> @Old_ÄTA
		begin
		
			exec [dbo].[ETL_FCObject_ÄTA]
				@ParentEventID = @ParentEventID
				,@ObjectReferenceID = @OldParentObjectReferenceID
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


GO
