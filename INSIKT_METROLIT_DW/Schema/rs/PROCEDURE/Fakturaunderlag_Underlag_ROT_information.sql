SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create procedure [rs].[Fakturaunderlag_Underlag_ROT_information]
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
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_ROT_information'
            ,@Description = @LogDescription

	declare @NewLine nvarchar(max) = CHAR(10)

	--declare @INSIKT_FCObjectDwID int = 7

	--select * from insikt.FCObject_Fakturaunderlag

	select
		[Information] = concat_ws(@NewLine
								,concat_ws(' ','Rotavdrag med', cast(cast(round(ROT.Property_Begärt_belopp,0) as int) as nvarchar(150)) + 'kr','på arbetskostnaden')
								,'Om Skatteverket efter begäran inte medger hel eller delvis utbetalning av Rot-avdraget äger vi rätt att omgående fakturera er återstående del av arbetskostnaden.'
								)
	from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ROT on 
            ROT.[FCObjectID] = fRad.[Property_Underlag]
	 where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 5
	
	



  
	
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
