SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE procedure [rs].[Fakturaunderlag_Underlag_ÄTA]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_FCObjectID int = null
	,@INSIKT_FCObjectDwID int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @Type nvarchar(4000), @ParamList nvarchar(4000), @ParentEventID int
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
set xact_abort, nocount on;
  
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    declare @LogDescription nvarchar(max) = 
        CONCAT('@INSIKT_FCProjectID = ',@INSIKT_FCProjectID,','
                ,'@INSIKT_FCObjectID = ',@INSIKT_FCObjectID,','
                ,'@INSIKT_FCObjectDwID = ',@INSIKT_FCObjectDwID,','
                ,'@INSIKT_UserID = ',@INSIKT_UserID,','
                ,'@INSIKT_UserName = ',@INSIKT_UserName,','
                ,'@INSIKT_LanguageID = ',@INSIKT_LanguageID, ''
                )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_ÄTA'
            ,@Description = @LogDescription

	 select
        [Kategori] = null --ppv.[VisibleName]-- Kopierat från RO
		,[ÄTA] = äta.Property_Nr
        ,[Datum] = äta.[Property_Upprättad] --null --CONVERT(nvarchar(10), tidrader.[Property_Datum], 120) saknar datum 
        ,[Beskrivning] = ISNULL(fRad.[Property_Beskrivning], '')
        ,[Antal] = 1 --ätarader.[Property_Antal]
        ,[Enhet] = 'st' --ätarader.Property_Enhet
        ,[Pris/Enhet] = NULLIF(fRad.[Property_Belopp_att_Fakturera], 0) -- ätarader.[Property_enhetspris]
        ,[Summa] = NULLIF(fRad.[Property_Belopp_att_Fakturera], 0)   -- IIF(NULLIF(äta.Property_Avtalat,0) is not null, äta.Property_Avtalat, (ISNULL(äta.[Property_Debiterbart_belopp], 0))) 
		,[Rubrik] = äta.[Property_Namn]
		--select * 
    from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_ÄTA] äta on 
            äta.[FCObjectID] = fRad.[Property_Underlag]
      --  left join [insikt].[FCObject_ÄTA_rader] ätarader on
      --      ätarader.[Property_ÄTA] = äta.[ID]
    --   left join [dw].[dim_Resultatkonto_Projekt] konto on 
    --       konto.[KontoID] = ätarader.[Property_Konto]
	--	left join [INSIKT_METROLIT_SYS].dbo.[FCObjectPropertyPredefinedValue] ppv on
	--		ppv.ValueString = ÄTArader.[Property_Kategori]
	--		and ppv.FCObjectPropertyID = 277 --Kategori
    where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 3 --Underlag (äta)
		--and ISNULL(ätarader.IsDeleted,0) = 0



		--	select * from insikt.FCObject_Fakturaunderlag where FCProjectID = 290

   -- order by 
   --     --konto.[L1_DisplayName]
   --     tidrader.[Property_Datum]
   --     ,anställd.[DisplayName]

  -- 	union all

		---- declare @INSIKT_FCObjectDwID int = 252
		--select 
		--[Kontogruppering] = 'Avtalat' --konto.[L1_DisplayName] --Vi kommer nog gå mot subcategory i BC istället för denna.
  --      ,[Datum] = null--CONVERT(nvarchar(10), äta.[Propert], 120) --Vad för datum ska jag lägga?
  --      ,[ÄTA] = äta.[Property_Nr]
  --      ,[Beskrivning] = äta.[Property_Beskrivning]
  --      ,[Antal] = null --äta.[Property_Antal]
  --      ,[Enhet] = null --predefinedValues.[VisibleName]
  --      ,[Enhetspris] = null --äta.[Property_Enhetspris]
  --      ,[Påslag] = null --ISNULL(äta.[Property_Arvode], 0)
  --      ,[Summa] = NULLIF(äta.Property_Avtalat, 0) --IIF(NULLIF(äta.Property_Avtalat,0) is not null, äta.Property_Avtalat, (ISNULL(ätarader.[Property_Debiterbart_belopp], 0))) --ätarader.[Property_Debiterbart_belopp]
			
		--from [insikt].[FCObject_Fakturaunderlag] f
		--	  inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
  --          fRad.[Property_Fakturaunderlag] = f.[ID]
  --      inner join [insikt].[FCObject_ÄTA] äta on 
  --          äta.[FCObjectID] = fRad.[Property_Underlag]
  --     -- inner join [insikt].[FCObject_ÄTA_rader] ätarader on
  --     --     ätarader.[Property_ÄTA] = äta.[ID]
  --     -- inner join [INSIKT_RO_SYS].[dbo].[FCObjectPropertyPredefinedValue] predefinedValues on 
  --     --     predefinedValues.[FCObjectPropertyID] = 19
  --     --     and predefinedValues.[ValueString] = ätarader.[Property_Enhet]
  --     -- inner join [dw].[dim_Konto_Projekt] konto on 
  --     --     konto.[KontoID] = ätarader.[Property_Konto]
		--where
		--	f.[ID] = 73 --@INSIKT_FCObjectDwID
		--	and ISNULL(fRad.[IsDeleted], 0) = 0
		--	and 
		--	(
		--		äta.[Property_Avtalat] >= 0
		--	)
  
	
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
