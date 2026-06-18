SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [rs].[Fakturaunderlag_Underlag_ROT]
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
            ,@EventTitle = 'RS: Fakturaunderlag_Underlag_Betalplan'
            ,@Description = @LogDescription

	declare @NewLine nvarchar(max) = CHAR(10)

	--declare @INSIKT_FCObjectDwID int = 7

	--select * from insikt.FCObject_Fakturaunderlag

	select
		[Benämning] = 'Materialkostnad'
		,[Summa] = ROT.Property_Matrialkostnad_Totalt
	from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ROT on 
            ROT.[FCObjectID] = fRad.[Property_Underlag]
	 where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 5
	union all
	select
		[Benämning] = 'Arbetskostnad'
		,[Summa] = ROT.Property_Arbetskostnad_Totalt_Arbetade_Timmar
	from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ROT on 
            ROT.[FCObjectID] = fRad.[Property_Underlag]
	 where
        f.[ID] = @INSIKT_FCObjectDwID
        and fRad.[Property_FakturaunderlagtypID] = 5
	union all
	select
		[Benämning] = concat_ws(@NewLine
								,'Preliminär skattereduktion är avdragen på arbetskostnaden med: '
								,'Här ska det vara något. Vet inte vad det är i exemplet'
								,concat_ws(' ',ROT.Property_Personnummer_1, ROT.Property_namn_1)
								,concat_ws(' ',ROT.Property_Personnummer_2, ROT.Property_namn_2)
								)
		,[Summa] = ROT.Property_Begärt_belopp * - 1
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
