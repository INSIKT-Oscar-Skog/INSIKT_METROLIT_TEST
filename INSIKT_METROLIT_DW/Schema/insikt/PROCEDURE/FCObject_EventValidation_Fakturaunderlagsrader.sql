SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--
-- Eventhantering för FCObject: ' + FCObject_EventValidation_Fakturaunderlagsrader'
--

-- Stubbkod för denna procedur är genererad via:
/*
exec [app].[Support_Generate_FCObjectEvent] 'INSIKT_METROLIT_SYS', 25'
*/
CREATE procedure [insikt].[FCObject_EventValidation_Fakturaunderlagsrader]
(
    @EventName nvarchar(50)
    ,@ID int
    ,@FCObjectID int
    ,@FCVersionID int = null
    ,@ElementKey nvarchar(50) = null
    ,@UserID int = null
    ,@FCObjectTypeID int = 25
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
            ,@EventTitle = 'FCObject_EventValidation_Fakturaunderlagsrader'
            ,@Description = @LogDescription

    declare  @EventStatus int = 1
            ,@EventMessage nvarchar(max) = ''


	
	declare @Fakturaunderlag int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 248) --Fakturaunderlag
            ,@FakturaunderlagtypID int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 249) --FakturaunderlagTypID
            ,@Underlag int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 250) -- Underlag
			,@Belopp_att_fakturera int = (select [ValueNumeric] from #objectPropertyValues where [FCObjectPropertyID] = 252) -- Underlag

    declare @Fakturaunderlagtyp nvarchar(150) = (select [DisplayName] from [dw].[base_Fakturaunderlagtyp] where [FakturaunderlagtypID] = @FakturaunderlagtypID)
   
    drop table if exists insikt.FCObject_fakturaunderlag_felsok
	select
		Fakturaunderlag = @Fakturaunderlag
		,FakturaunderlagTypID = @FakturaunderlagtypID
		,underlag = @Underlag
		,FakturaunderlagTyp = @Fakturaunderlagtyp
	into
		insikt.FCObject_fakturaunderlag_felsok


    if @EventName like '%ing'
    begin
        --
        -- Changing
        --
        print 'FCObject is about to be changed (or created)'

		if @EventName = 'FCObject_Inserting'
		begin
		
			if exists (
			select 1
			from #objectPropertyValues
			where
				[FCObjectPropertyID] = 249 -- Fakturaunderlagstyp
				and [ValueNumeric] is null
			)
			begin

				select
					@EventStatus = -1
					,@EventMessage = 'Välj fakturaunderlagstyp'

			end

			if @FakturaunderlagtypID in (1, 2, 3)
			begin

				if @Underlag is null
				begin
					select
						 @EventStatus = -1
						,@EventMessage = 'Ett underlag måste väljas för typen ' + @Fakturaunderlagtyp + '.'
				end
			end
		end
    end
    else if @EventName like '%ed'
    begin
        --
        -- Changed
        --
        print 'FCObject is changed (or created)'

		if exists(
		select 1
		from #objectPropertyValues
		where 
			[FCObjectPropertyID] = 252 --Belopp att fakturera
			and HasChanged = 1)

		begin
			update f
			set f.Property_Belopp_utan_påslag = @Belopp_att_fakturera
			from insikt.FCObject_Fakturaunderlagsrader f
			where ID = @ID
		end


	





	
		--if @FakturaunderlagtypID = 3 and exists (select 
		--						1
		--					from 
		--					insikt.FCObject_fakturaunderlagsrader_Underlag_FCObjectProperty_ÄTA_Delfakturerad ätaDel
		--						inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on
		--							fRad.Property_Underlag = ätaDel.FCObjectID_Parent
		--					where
		--					fRad.Property_Underlag = @Underlag)
		--begin
		--	exec [dbo].[ETL_FCObject_Fakturaunderlag_Delfakturering] @ParentEventID = @ParentEventID, @ObjectReferenceID = @Underlag
		--end
		--else if @FakturaunderlagtypID = 3 -- detta för att uppdatera ett ÄTA underlag (kolumn fakturaundaunderlag)
		--begin
		--	declare @ÄTAId int = (
		--		select 
		--			ID = äta.ID
		--		from insikt.FCObject_Fakturaunderlagsrader_Underlag_FCObjectProperty_Underlag underlag
		--			inner join insikt.FCObject_ÄTA äta on
		--				underlag.FCObjectID = äta.FCObjectID
		--		where 
		--			KoppladRad_FCObjectID = @FCObjectID)
		--
		--		exec [dbo].[ETL_FCObject_ÄTA] @ParentEventID = @ParentEventID, @ObjectReferenceID = @ÄTAId
		--
		--end



		declare @RowDeleted int = 0

		if @EventName = 'FCObject_Deleted'
        begin

			set @RowDeleted = 1

            delete fRad 
            from [insikt].[FCObject_Fakturaunderlagsrader] fRad
            where
                [ID] = @ID

        end

		declare @INSIKT_Fakturaunderlag_Nr nvarchar(50) = (select cast(Property_Nr as nvarchar(50)) from insikt.FCObject_Fakturaunderlag where ID = @Fakturaunderlag)



		create table #referensnyckel(referensnyckel nvarchar(max)) -- används för tider och kostnader

		if @FakturaunderlagtypID = 1
		begin
			update k
				set k.Property_Insikt_fakturaunderlag_nr = iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Fakturaunderlag_Underlag_Kostnader k
			where
				k.FCObjectID = @Underlag

			insert into #referensnyckel(referensnyckel)	
			select
				referensnyckel = Property_Referensnyckel
			from
				insikt.FCObject_Fakturaunderlag_Underlag_Kostnadsrader kRad
				inner join insikt.FCObject_Fakturaunderlag_Underlag_Kostnader kUnderlag on
						kRad.Property_Underlag_kostnader = kUnderlag.ID
			where
				kUnderlag.FCObjectID = @underlag

			-- här ska vi ha update
			update k
				set k.Property_FakturaunderlagID = iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Kostnader k
				inner join #referensnyckel ref on
					ref.referensnyckel = k.Property_Referensnyckel

		end
		if @FakturaunderlagtypID = 2
		begin
			update t
				set t.Property_Insikt_fakturaunderlag_nr =  iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Fakturaunderlag_Underlag_Tid t
			where
				t.FCObjectID = @Underlag

			insert into #referensnyckel(referensnyckel)
			select
				referensnyckel = Property_Referensnyckel
			from
				insikt.FCObject_Fakturaunderlag_Underlag_Tidrader tRad
				inner join insikt.FCObject_Fakturaunderlag_Underlag_Tid tUnderlag on
						tUnderlag.ID = tRad.Property_Underlag_tid
			where
				tUnderlag.FCObjectID = @Underlag

			-- här ska vi ha update
			update t
				set t.Property_FakturaunderlagID = iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Tider t
				inner join #referensnyckel ref on
					ref.referensnyckel = t.Property_Referensnyckel

		end
		if @FakturaunderlagtypID = 3 
		begin
			-- för delfakturering
			if exists (select 
								1
							from 
							insikt.FCObject_fakturaunderlagsrader_Underlag_FCObjectProperty_ÄTA_Delfakturerad ätaDel
								inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on
									fRad.Property_Underlag = ätaDel.FCObjectID_Parent
							where
							fRad.Property_Underlag = @Underlag)
			begin
				exec [dbo].[ETL_FCObject_Fakturaunderlag_Delfakturering] @ParentEventID = @ParentEventID, @ObjectReferenceID = @Underlag
			end
			else
			begin
				-- för vanliga äta
				update äta 
				set äta.Property_Fakt_Märke = iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
				--*
				from
					insikt.FCObject_ÄTA äta
				where
					äta.FCObjectID = @Underlag
			end				
		end
		if @FakturaunderlagtypID = 4
		begin
			update bp
				set bp.Property_Insikt_fakturaunderlag_nr =  iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Fakturaunderlag_Underlag_Betalplan bp
			where
				bp.FCObjectID = @Underlag
				
		end
		if @FakturaunderlagtypID = 5
		begin
			update rt
				set rt.Property_Insikt_fakturaunderlag_nr = iif(@RowDeleted = 0,@INSIKT_Fakturaunderlag_Nr,null)
			from
				insikt.FCObject_Fakturaunderlag_Underlag_ROT rt
			where
				rt.FCObjectID = @Underlag
		end



        --
        -- Uppdatera beräkningarna för fakturaunderlagsraden
        --
        exec [dbo].[ETL_FCObject_Fakturaunderlagsrader]
            @ParentEventID = @ParentEventID
            ,@ObjectReferenceID = @ID

        --
        -- Om fakturaunderlagsraden har förändrats uppdatera beräkningar för fakturaunderlaget
        --
        exec [dbo].[ETL_FCObject_Fakturaunderlag]
            @ParentEventID = @ParentEventID
            ,@ObjectReferenceID = @Fakturaunderlag
       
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
