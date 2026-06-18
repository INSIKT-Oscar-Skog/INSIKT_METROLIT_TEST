SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Inköp-rader'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 17'
*/
CREATE procedure [insikt].[FCObject_EventValidation_Inköp_rader]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 17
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

    declare @LogDescription nvarchar(max) = '@EventName = ' + @EventName
                            + iif(@ID is null, N'', N', @ID = ' + CAST(@ID as nvarchar(MAX)))
                            + iif(@FCObjectID is null, N'', N', @FCObjectID = ' + CAST(@FCObjectID as nvarchar(MAX)))
                            + iif(@FCVersionID is null, N'', N', @FCVersionID = ' + CAST(@FCVersionID as nvarchar(MAX)))
                            + iif(@ElementKey is null, N'', N', @ElementKey = ' + @ElementKey)
                            + iif(@UserID is null, N'', N', @UserID = ' + CAST(@UserID as nvarchar(MAX)))
                            + iif(@FCObjectTypeID is null, N'', N', @FCObjectTypeID = ' + CAST(@FCObjectTypeID as nvarchar(MAX)))

    exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'FCObject_EventValidation_Inköp-rader'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''

		
			
		
    declare @Inköp int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 132)
          --  ,@Målpris as decimal(28,6) = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 135)
            ,@Avser as decimal(28,6) = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 136)
            ,@Inköpspris as decimal(28,6) = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 137)

	if @EventName like '%updating'
	begin
	 select
            [Inköp] = inköp.[ID]
            ,[Kalkyl] = inköp.[Property_Kalkyl]
           -- ,[Målpris] = ISNULL(SUM(inköpRader.[Property_Målpris]), 0) + @Målpris
            ,[Avser] = ISNULL(SUM(inköpRader.[Property_Avser]), 0) + @Avser
            ,[Inköpspris] = ISNULL(SUM(inköpRader.[Property_Inköpspris]), 0) + @Inköpspris
        into #ValideringUpdating
        from [insikt].[FCObject_Inköp] inköp 
            left join [insikt].[FCObject_Inköp_rader] inköpRader on 
                inköpRader.[Property_Inköp] = inköp.[ID]
                and inköprader.[ID] <> @ID
				and ISNULL(inköpRader.[IsDeleted], 0) = 0
        where
            inköp.[ID] = @Inköp	
        group by
            inköp.[ID]
            ,inköp.[Property_Kalkyl]

        --if exists (
        --    select 1 from #ValideringUpdating where [Målpris] > [Kalkyl]
        --)
        --begin
        --    set @EventStatus = -1
        --    set @EventMessage = 'Målpriset får inte överstiga produktionsbudget på kontot'
        --end
        --else 
		if exists (
            select 1 from #ValideringUpdating where [Avser] > [Kalkyl]
        )
        begin
            set @EventStatus = -1
            set @EventMessage = 'Avser får inte överstiga Inköpsbudget på kontot'
        end
 --       else if exists (
 --           select 1 from #ValideringUpdating where [Inköpspris] > [Kalkyl]
 --       )
 --       begin
 --           set @EventStatus = -1
 --           set @EventMessage = 'Inköpspriset får inte överstiga Inköpsbudget på kontot'
 --       end


	end

	 if @EventName like '%inserting'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'
    
        select
            [Inköp] = inköp.[ID]
            ,[Kalkyl] = inköp.[Property_Kalkyl]
          --  ,[Målpris] = ISNULL(SUM(inköpRader.[Property_Målpris]), 0) + @Målpris
            ,[Avser] = ISNULL(SUM(inköpRader.[Property_Avser]), 0) + @Avser
            ,[Inköpspris] = ISNULL(SUM(inköpRader.[Property_Inköpspris]), 0) + @Inköpspris
        into #Validering
        from [insikt].[FCObject_Inköp] inköp 
            left join [insikt].[FCObject_Inköp_rader] inköpRader on 
                inköpRader.[Property_Inköp] = inköp.[ID]
				and ISNULL(inköpRader.[IsDeleted], 0) = 0
               -- and inköprader.[ID] <> @ID
        where
            inköp.[ID] = @Inköp
        group by
            inköp.[ID]
            ,inköp.[Property_Kalkyl]

        --if exists (
        --    select 1 from #Validering where [Målpris] > [Kalkyl]
        --)
        --begin
        --    set @EventStatus = -1
        --    set @EventMessage = 'Målpriset får inte överstiga produktionsbudget på kontot'
        --end
        --else 
		if exists (
            select 1 from #Validering where [Avser] > [Kalkyl]
        )
        begin
            set @EventStatus = -1
            set @EventMessage = 'Avser får inte överstiga Inköpsbudget på kontot'
        end
--        else if exists (
--            select 1 from #Validering where [Inköpspris] > [Kalkyl]
--        )
--        begin
--            set @EventStatus = -1
--            set @EventMessage = 'Inköpspriset får inte överstiga Inköpsbudget på kontot'
--        end
        
       

    end

	  --För att uppdatera Inköp-rader till korrekt inköpsnummer ifall det tas bort rader.	
	if @EventName = 'FCObject_Deleted' 
	begin
		
		;WITH cte AS (
		SELECT 
		    [ID] = inköpsRader.[ID]
			,[FCObjectID] = inköpsRader.[FCObjectID]
			,[FCProjectID] = inköpsRader.[FCProjectID]
			,[FCVersionID] = inköpsRader.[FCVersionID]
			,[Inköp] = inköpsRader.Property_Inköp
			,ROW_NUMBER() OVER (PARTITION BY inköpsRader.Property_Inköp ORDER BY inköpsRader.CreatedDate) as InköpsnummerID
		FROM insikt.FCObject_Inköp_rader inköpsRader
			where ISNULL(inköpsRader.IsDeleted,0) = 0
			--and inköpsRader.FCProjectID = 463
		            
			)

			UPDATE inköpsRader
			SET inköpsRader.property_InköpsnummerID = c.InköpsnummerID
			FROM insikt.FCObject_Inköp_rader inköpsRader
			JOIN cte c ON inköpsRader.ID = c.ID;
	end

	--För hantering av återaktivering av inköpsrader så att de får nästa aktuella inköpsnummer.	
	if @EventName = 'FCObject_UnDeleted' 
	begin
		
	Declare @MAXInköpsnummerID int 
    SELECT 
     
		 @MAXInköpsnummerID = ISNULL(MAX(inköpsRader.Property_InköpsnummerID),0)

		 --select * 
    FROM insikt.FCObject_Inköp_rader inköpsRader
		where inköpsRader.Property_Inköp = @Inköp 
		and inköpsRader.IsDeleted = 0
		and inköpsRader.ID <> @ID

		

		UPDATE inköpsRader
		SET inköpsRader.property_InköpsnummerID = @MAXInköpsnummerID + 1
		FROM insikt.FCObject_Inköp_rader inköpsRader
		where inköpsRader.ID = @ID
	

	end

    if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'

		
  --      select
  --          [Inköp] = inköp.[ID]
  --          ,[Kalkyl] = inköp.[Property_Kalkyl]
  --         -- ,[Målpris] = ISNULL(SUM(inköpRader.[Property_Målpris]), 0) + @Målpris
  --          ,[Avser] = ISNULL(SUM(inköpRader.[Property_Avser]), 0) + @Avser
  --          ,[Inköpspris] = ISNULL(SUM(inköpRader.[Property_Inköpspris]), 0) + @Inköpspris
  --      into #Validering
  --      from [insikt].[FCObject_Inköp] inköp 
  --          left join [insikt].[FCObject_Inköp_rader] inköpRader on 
  --              inköpRader.[Property_Inköp] = inköp.[ID]
  --              and inköprader.[ID] <> @ID
  --      where
  --          inköp.[ID] = @Inköp
  --      group by
  --          inköp.[ID]
  --          ,inköp.[Property_Kalkyl]

		
  --      --if exists (
  --      --    select 1 from #Validering where [Målpris] > [Kalkyl]
  --      --)
  --      --begin
  --      --    set @EventStatus = -1
  --      --    set @EventMessage = 'Målpriset får inte överstiga kalkylen på kontot'
  --      --end
  --      --else 
		--if exists (
  --          select 1 from #Validering where [Avser] > [Kalkyl]
  --      )
  --      begin
  --          set @EventStatus = -1
  --          set @EventMessage = 'Avser får inte överstiga kalkylen på kontot'
  --      end
  --      else if exists (
  --          select 1 from #Validering where [Inköpspris] > [Kalkyl]
  --      )
  --      begin
  --          set @EventStatus = -1
  --          set @EventMessage = 'Inköpspriset får inte överstiga kalkylen på kontot'
  --      end
 
    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

		exec [dbo].[ETL_FCObject_Inköp_rader]
			 @ParentEventID = @ParentEventID
			 ,@ObjectReferenceID = @ID

        exec [dbo].[ETL_FCObject_Inköp]
            @ParentEventID = @ParentEventID
            ,@ObjectReferenceID = @Inköp
    

        -- Räkna om kvar i inköp
        -- update inköp
        -- set inköp.[Kvar] = isnull(inköp.Property_Kalkyl, 0) - isnull(inköp.Property_Avser, 0)
        -- -- select *
        -- from [insikt].[FCObject_Inköp] inköp
		-- where inköp.ID = @Inköp

		
        if exists (
            select 1
            from #objectPropertyValues
            where
                [FCObjectPropertyID] = 139 -- I prognos
                or [HasChanged] = 1
				or [ValueNumeric] = 1
        )
        begin

		
            --
            -- Trigga procedur för laddning av faktatabell vid förändring av egenskapen I prognos
            --
            insert into [dbo].[FCProject_TriggerIncUpdateEvent]
            (
                [FCProjectID]
                ,[FCVersionID]
                ,[ProcessAdd_Inköp]
            )
            select distinct
                [FCProjectID]
                ,[FCVersionID]
                ,[ProcessAdd_Inköp] = 1
            from [insikt].[FCObject_Inköp_rader]
            where
                [ID] = @ID

        end

   
    end

    select
        [Status] = @EventStatus
        ,[Message] = @EventMessage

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
