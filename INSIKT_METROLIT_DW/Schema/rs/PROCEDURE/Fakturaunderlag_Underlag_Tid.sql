SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE procedure [rs].[Fakturaunderlag_Underlag_Tid]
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
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_Tid'
            ,@Description = @LogDescription

    select
        [Kontogruppering] = konto.[L0_DisplayName] -- Kopierat från RO
        ,[Datum] = CONVERT(nvarchar(10), tidrader.[Property_Datum], 120)
        ,[Anställd] = anställd.[DisplayName]
        ,[Beskrivning] = ISNULL(fRad.[Property_Beskrivning], '')
        ,[Antal] = tidrader.[Property_Fakturerbar_tid] --tidrader.[Property_Antal]
        ,[Enhet] = 'tim'
        ,[Pris/Enhet] = tidrader.[Property_A_pris]
        ,[Summa] = tidrader.[Property_Belopp_att_fakturera]
		,[Påslag] = fRad.[Property_Påslag]
		--select * 
    from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tid] tid on 
            tid.[FCObjectID] = fRad.[Property_Underlag]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Tidrader] tidrader on
            tidrader.[Property_Underlag_tid] = tid.[ID]
        inner join [dw].[dim_Resultatkonto_Projekt] konto on 
            konto.[KontoID] = tidrader.[Property_KontoID]
        inner join [dw].[base_Anställd] anställd on 
            anställd.[AnställdID] = tidrader.[Property_AnställdID]
    where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 2 --Underlag (Tid)
		and ISNULL(tidrader.IsDeleted,0) = 0
    order by 
        --konto.[L1_DisplayName]
        tidrader.[Property_Datum]
        ,anställd.[DisplayName]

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
