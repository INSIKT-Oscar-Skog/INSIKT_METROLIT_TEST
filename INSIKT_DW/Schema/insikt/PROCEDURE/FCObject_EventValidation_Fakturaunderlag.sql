
--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Fakturaunderlag'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 26'
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlag]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 26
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
            ,@EventTitle = 'FCObject_EventValidation_Fakturaunderlag'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''

	 if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'

        if exists (
        select 1
        from #objectPropertyValues
        where
            [FCObjectPropertyID] = 238 -- Beskrivning
            and [HasChanged] = 1
            and LEN([ValueString]) > 100
        )
        begin

            select
                @EventStatus = -1
                ,@EventMessage = 'Beskrivningen får inte vara längre än 100 tecken.'

        end

        if exists (
        select 1
        from #objectPropertyValues
        where
            [FCObjectPropertyID] = 247 -- Intern kommentar
            and [HasChanged] = 1
            and LEN([ValueString]) > 250
        )
        begin

            select
                @EventStatus = -1
                ,@EventMessage = 'Interna kommentaren får inte vara längre än 250 tecken.'

        end

		if @EventName = 'FCObject_Inserting'
		begin
			if exists(
				select 1
				from
					 #objectPropertyValues
				where
					FCObjectPropertyID = 242
					and ValueNumeric = -14
				)
			begin
				select
			        @EventStatus = -1
			        ,@EventMessage = 'Vår referens saknar värde'
			end
		end


		--if exists(
		--select 1
        --from #objectPropertyValues
        --where
        --    [FCObjectPropertyID] = 342 -- Intern kommentar
		--	and [ValueNumeric] = -28
        --)
        --begin
		--
        --    select
        --        @EventStatus = -1
        --        ,@EventMessage = 'Fakturaunderlag saknar artikel.'
		--
        --end

		--select * from INSIKT_METROLIT_SYS.dbo.FCObjectType
		--
		--select * from insikt_metrolit_sys.dbo.FCObjectProperty
		--where FCObjectTypeID = 26

		--drop table if exists insikt.FCObjectFakturaunderlagValidering
		--select
		--	*
		--into insikt.FCObjectFakturaunderlagValidering
		--from
		--	#objectPropertyValues
		--
		
		--select * from insikt_metrolit_sys.dbo.FCObjectProperty
		--where FCObjectTypeID = 26
		--
		--select * from insikt.FCObjectFakturaunderlagValidering
		-- 400040-23
		--update f
		--set f.ValueString = Null
		--from insikt.FCObjectFakturaunderlagValidering f
		--where f.FCObjectPropertyID = 341
		--drop table if exists #fakturaunderlag_validering
		--select 
		--	FCObjectPropertyID = f.FCObjectPropertyID
		--	,ValCol = iif(coalesce(cast(f.ValueNumeric as nvarchar(max)),f.ValueString,null) is not null,1,0)
		--into #fakturaunderlag_validering
		---- select * 
		--from insikt.FCObjectFakturaunderlagValidering f
		--where FCObjectPropertyID in (241,242,243,340,341,342,343,345)
		--


		--declare  @EventStatus int = 1
        --    ,@EventMessage nvarchar(max) = ''
		--
		--if exists(
		--select 
		--	1
		--from #fakturaunderlag_validering
		--having sum(ValCol) = Count(*)
		--)
		--begin
		--	select 1
		--end
		--else
		--begin
		--	declare @fakturaunderlag_Prop nvarchar(max) = (select string_agg (case when fc.VisibleName is null then fc.[Name] else fc.VisibleName end,',')
		--	
		--	from INSIKT_METROLIT_SYS.dbo.FCObjectProperty fc
		--		 inner join #fakturaunderlag_validering val on
		--				val.FCObjectPropertyID = fc.ID
		--				and val.ValCol = 0
		--	)
		--	
		--	select
        --                @EventStatus = -1
        --                ,@EventMessage = 'Fakturaunderlaget kan inte skickas då värden saknas på egenskaperna: '+ @fakturaunderlag_Prop
		--
		--
		--	
		--end
		--
		--
		--
		--select
		--	@EventStatus
		--	,@EventMessage
		--



		--drop table if exists insikt.FCObjectFakturaunderlagValidering
		--select
		--	*
		--into insikt.FCObjectFakturaunderlagValidering
		--from
		--	#objectPropertyValues
		

        if @EventName = 'FCObject_Updating'
        begin


			select 
				FCObjectPropertyID = f.FCObjectPropertyID
				,ValCol = iif(coalesce(cast(f.ValueNumeric as nvarchar(max)),nullif(f.ValueString,''),null) is not null,1,0)
				into #fakturaunderlag_validering
			from 
				#objectPropertyValues f
			where 
				f.FCObjectPropertyID in (241,242,243,340,342,343,345)

			-- om det fakturaunderlagets är ROT, validera då inte mot er ref, märkning, artikelnummer och motpart.

			if exists(select 1 from	
				insikt.FCObject_Fakturaunderlag fUnderlag
			where
				fUnderlag.ID = @ID
				and Property_Kundtyp = 4
			)
			begin
				update fv
				set ValCol = 1
				from #fakturaunderlag_validering fv
				where FCObjectPropertyID in (241,340,342,345)
			end

			if exists (
            select 1
            from #objectPropertyValues
            where
                [FCObjectPropertyID] = 245 -- Skicka
                and [HasChanged] = 1
                and [ValueNumeric] = 1
            )
            begin

                 -- Kolla ifall underlaget har några kostnadsrader
                if not exists (
                    select 1
                    from [insikt].[FCObject_Fakturaunderlagsrader]
                    where
                        [Property_Fakturaunderlag] = @ID
                )
                begin

                    select
                        @EventStatus = -1
                        ,@EventMessage = 'Fakturaunderlaget kan inte markeras som "Klar" eftersom den saknar fakturaunderlagsrader'

                end
				else
                begin
				if exists(
						select 
							1
						from #fakturaunderlag_validering
						having sum(ValCol) = Count(*)
						)
						begin
							-- Validering: Kolla om belopp att fakturea är negativt
							if(select Property_Belopp_att_fakturera from insikt.FCObject_Fakturaunderlag where ID = @ID) < 0
							begin
								select
									 @EventStatus = -1
									,@EventMessage = 'Fakturaunderlaget kan inte markeras som "Klar" eftersom belopp att fakturera är negativt'
							end
							else
							begin -- Validering OK: Bekräftelse på att skicka fakturaunderlaget
							 select 
						         @EventStatus = 0
						         ,@EventMessage = 'Är du säker på att du vill skicka fakturaunderlaget? När du skickar fakturaunderlaget så låses det och kan inte ändras mer.'
							end
						end
						else
						begin
							declare @fakturaunderlag_Prop nvarchar(max) = (select string_agg (case when fc.VisibleName is null then fc.[Name] else fc.VisibleName end,',')
							
							from INSIKT_METROLIT_SYS.dbo.FCObjectProperty fc
								 inner join #fakturaunderlag_validering val on
										val.FCObjectPropertyID = fc.ID
										and val.ValCol = 0
							)
							
							select
						                @EventStatus = -1
						                ,@EventMessage = 'Fakturaunderlaget kan inte skickas då värden saknas på egenskaperna: '+ @fakturaunderlag_Prop


			
						end

                    -- Bekräftelse på att skicka fakturaunderlaget
                


                end


            end



			--declare @validation int = 0

            --if exists (
            --select 1
            --from #objectPropertyValues
            --where
            --    [FCObjectPropertyID] = 245 -- Skicka
            --    and [HasChanged] = 1
            --    and [ValueNumeric] = 1
            --)
            --begin
			--
            --     -- Kolla ifall underlaget har några kostnadsrader
            --    if not exists (
            --        select 1
            --        from [insikt].[FCObject_Fakturaunderlagsrader]
            --        where
            --            [Property_Fakturaunderlag] = @ID
            --    )
            --    begin
			--
            --        select
            --            @EventStatus = -1
            --            ,@EventMessage = 'Fakturaunderlaget kan inte markeras som "Klar" eftersom den saknar fakturaunderlagsrader'
			--
            --    end
            --    else
            --    begin
			--
            --        -- Bekräftelse på att skicka fakturaunderlaget
            --        select 
            --            @EventStatus = 0
            --            ,@EventMessage = 'Är du säker på att du vill skicka fakturaunderlaget? När du skickar fakturaunderlaget så låses det och kan inte ändras mer.'
			--
			--
            --    end
			--
            --end

        end
        
    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

        if @EventName = 'FCObject_Inserted'
        begin

            -- Sätt löpnummer på nytt fakturaunderlag
            declare @NästaLöpnummer int

            select 
                @NästaLöpnummer = ISNULL(MAX(TRY_CAST(f.[Property_Nr] as int)) + 1, 1)
            from [insikt].[FCObject_Fakturaunderlag] f
            where
                f.[FCProjectID] = @ElementKey 

            update f
            set [Property_Nr] = @NästaLöpnummer
                ,[Property_Internt_fakturanummer] = CAST(@NästaLöpnummer as nvarchar(50)) + ':' + @ElementKey
                ,[Property_Skicka] = 0 --Nollställ "Skicka" vid skapande av nytt fakturaunderlag
            from
                [insikt].[FCObject_Fakturaunderlag] f
            where
                f.[ID] = @ID

        end

        if @EventName = 'FCObject_Updated'
        begin

            --
            -- Ifall checkboxen "Skicka" har bockats i kör proceduren ETL_FCObject_Fakturaunderlag_Skicka
            -- Ändra även statusen till "Håller på att skickas" samt lås fakturaunderlaget
            --
            if exists (
            select 1
            from #objectPropertyValues
            where
                [FCObjectPropertyID] = 245 -- Skicka
                and [HasChanged] = 1
                and [ValueNumeric] = 1
            )
            begin

                --update f
                --set [Property_FakturaunderlagstatusID] = 3 --Håller på att skickas
                --    ,[IsReadOnly] = 1 --Lås skrivbarheten
                --from [insikt].[FCObject_Fakturaunderlag] f
                --where
                --    f.[ID] = @ID
                --
                --update fRad
                --set [IsReadOnly] = case when isnull(frad.IsReadOnly,0) = 0 then 1 else 0 end--Lås skrivbarheten
                --from [insikt].[FCObject_Fakturaunderlagsrader] fRad
                --where
                --    fRad.[Property_Fakturaunderlag] = @ID
				


				--uppdaterar statusen på fakturaunderlaget.
				exec [insikt].[FCObject_Fakturaunderlag_SendSalesorders_Set_Fakturaunderlagstatus] @ObjectReferenceID = @ID, @CallFromEventValidation = 1
				--
				---- skicka fakturaunderlag data
				--
				exec [insikt].[FCObject_Fakturaunderlag_Send_SalesOrders] @ObjectReferenceID = @ID
				----
				------ skicka billaga. 10/3: Den här är helt onödig då den är beroende av response från send_salesorders. Den får ligga som ett steg istället i agent jobbet. bc\triandori
				--exec [insikt].[FCObject_Fakturaunderlag_Send_Attachement] @ObjectReferenceID = @ID
				
				--exec [dbo].[ETL_FCObject_Fakturaunderlag_Skicka] @ObjectReferenceID = @ID

                --update fk
                --set [Property_FakturaunderlagstatusID] = 3 --Håller på att skickas
                --    ,[IsReadOnly] = 1 --Lås skrivbarheten
                --from [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] fk
                --    inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                --        fRad.[Property_Underlag] = fk.[FCObjectID]
                --    inner join [insikt].[FCObject_Fakturaunderlag] f on
                --        f.[ID] = fRad.[Property_Fakturaunderlag]
                --where
                --    f.[ID] = @ID
				--
                --update ft
                --set [Property_FakturaunderlagstatusID] = 3 --Håller på att skickas
                --    ,[IsReadOnly] = 1 --Lås skrivbarheten
                --from [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] ft
                --    inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                --        fRad.[Property_Underlag] = ft.[FCObjectID]
                --    inner join [insikt].[FCObject_Fakturaunderlag] f on
                --        f.[ID] = fRad.[Property_Fakturaunderlag]
                --where
                --    f.[ID] = @ID

                -- update äta
                -- set [Property_Status] = 3 --Håller på att skickas --Lägg till en status som är håller på att skickas i ÄTA
                --     ,[IsReadOnly] = 1 
                -- from [insikt].[FCObject_ÄTA] äta
                --     inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
                --         fRad.[Property_Underlag] = äta.[FCObjectID]
                --     inner join [insikt].[FCObject_Fakturaunderlag] f on
                --         f.[ID] = fRad.[Property_Fakturaunderlag]
                -- where
                --     f.[ID] = @ID

                --exec [dbo].[ETL_FCObject_Fakturaunderlag_Skicka]
                --    @ParentEventID = @ParentEventID
                --    ,@ObjectReferenceID = @ID

            end

        end
	

		 if exists (
            select 1
            from #objectPropertyValues
            where
                [FCObjectPropertyID] = 343 -- kundtyp
                and [HasChanged] = 1
                and [ValueNumeric] = 99
            )
			begin
				
				update fk
					set fk.Property_Märkning = projProp.Märkning_78
					    ,fk.Property_Fakturaadress = projProp.Fakturaadress_81
					    ,fk.Property_Artikelnummer = projProp.Artikelnummer_80
						,fk.Property_Er_referens = projprop.Referens_79
				from
					insikt.FCObject_Fakturaunderlag fk
					inner join dw.base_FCProject_FCProjectSource_PropertyValues projProp on
							projProp.FCProjectID = fk.FCProjectID
					where fk.ID = @ID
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


