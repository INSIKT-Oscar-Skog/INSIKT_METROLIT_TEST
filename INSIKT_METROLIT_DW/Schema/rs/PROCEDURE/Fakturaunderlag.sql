SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE procedure [rs].[Fakturaunderlag]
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
            ,@EventTitle = 'RS: FCObject_Fakturaunderlag'
            ,@Description = @LogDescription

    select
		[Nr] = f.[Property_Nr]
        ,[Projekt] = fcp.[Name]
        ,[Projektnummer] = fcp.[Code]
        ,[Kund] = kund.[Name]
        ,[Namn] = f.[Property_Namn]
        ,[Beskrivning] = f.[Property_Beskrivning]
        ,[Vår referens] = anst.[DisplayName] --f.[Property_Vår_referens]
        ,[Er referens] = ISNULL(f.[Property_Er_referens], '')
        ,[Betalningsvilkor] = betalningsvilkor.[DisplayName]
		,[KundOrganisationsnummer] = customer.[companyRegistrationNumber]
		,[Fakturamail] = f.[Property_Fakturaadress]
		,[Märkning] = f.[Property_Märkning]
        ,[Belopp] = f.[Property_Belopp_att_fakturera]
		,[Underlagsdatum] = f.[CreatedDate]
		,[Artikelnummer] = f.[Property_Artikelnummer]
		-- select *
    from [insikt].[FCObject_Fakturaunderlag] f
        inner join [dw].[base_FCProject] fcp on 
            fcp.[FCProjectID] = f.FCProjectID
        left join [dw].[base_Kund] kund on 
            kund.[KundID] = f.[Property_KundID]
		left join [INSIKT_METROLIT_SA].[unit4].[Customers] customer on
			customer.customerId = kund.Code
        left join [dw].[base_Fakturaunderlagbetalningsvilkor] betalningsvilkor on 
            betalningsvilkor.[FakturaunderlagbetalningsvilkorID] = f.[Property_FakturaunderlagbetalningsvilkorID]
		left join [dw].[base_Anställd] anst on
			anst.[AnställdID] = f.[Property_Vår_referens]
    where
        [ID] = @INSIKT_FCObjectDwID

		--54 

	
 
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
