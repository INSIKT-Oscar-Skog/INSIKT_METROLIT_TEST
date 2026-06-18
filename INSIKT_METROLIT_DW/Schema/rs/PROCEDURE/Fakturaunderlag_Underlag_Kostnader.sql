SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE procedure [rs].[Fakturaunderlag_Underlag_Kostnader]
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
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_Kostnader'
            ,@Description = @LogDescription

    select
        [Kontogruppering] = konto.[L1_DisplayName] -- Kanske inte är rätt men kopierar detta från RO just nu.
        ,[Datum] = CONVERT(nvarchar(10), kostnadsrader.[Property_Datum], 120)
        ,[Leverantör] = IIF(leverantör.[LeverantörID] < 0, '', leverantör.[Name])
        ,[Beskrivning] = fRad.[Property_Beskrivning]
        ,[Antal] = 1
        ,[Enhet] = 'st'
        ,[Påslag] = ISNULL(kostnadsrader.[Property_Arvode], 0)
        ,[Summa] = kostnadsrader.[Property_Belopp_att_fakturera_inkl_arvode]
		,[SummaExclArvode] = kostnadsrader.[Property_Belopp_att_fakturera_exkl_arvode]
		,[Fakturanummer] = kostnadsrader.[Property_Fakturanummer]
    from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnader] kostnader on 
            kostnader.[FCObjectID] = fRad.[Property_Underlag]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader] kostnadsrader on
            kostnadsrader.[Property_Underlag_kostnader] = kostnader.[ID]
        inner join [dw].[dim_Resultatkonto_Projekt] konto on 
            konto.[KontoID] = kostnadsrader.[Property_KontoID]
        inner join [dw].[base_Leverantör] leverantör on 
            leverantör.[LeverantörID] = kostnadsrader.[Property_LeverantörID]
    where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 1 --Underlag (Kostnader)
		and ISNULL(kostnadsrader.[IsDeleted],0) = 0
    order by 
        konto.[L1_DisplayName]
        ,kostnadsrader.[Property_Datum]
        ,leverantör.[Name]

	
        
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
