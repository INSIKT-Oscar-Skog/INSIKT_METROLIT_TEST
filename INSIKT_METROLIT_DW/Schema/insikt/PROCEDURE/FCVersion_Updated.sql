SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [insikt].[FCVersion_Updated] 
	@EventName nvarchar(50)
	,@FCVersionID int
	,@CompanyID int = null
	,@FiscalYear int = null
	,@Type int = null -- FCTYPE!!!
	,@OriginVersionID int = null
	,@FCCategoryID int = null
	,@PeriodMonth int = null
	,@PreviousBudgetID int = null
	,@PreviousPrognosID int = null
	,@UserID int = null
	,@ParentEventID int = null
	,@CallFromINSIKT bit = 1
AS
BEGIN
	--
	-- Uppdatera Planeringsversionsraden
	-- 

	UPDATE pv
    set [Month] = [app].[Month](pv.[PeriodMonth] * 100 + 1)
		,[IDWithinType] = --Justera denna så att den kör per projekt
			case
                when
                    originVersion.[Type] = pv.[Type] and originVersion.[FiscalYear] = pv.[FiscalYear] 
                then
                    ISNULL(originVersion.[IDWithinType], 1) + 1 
                else 
                    1 
            end
		,[NrOfLockedPeriods] =
            case 
                when
                    pv.[Type] in (2)
                then
                    right(pv.[PeriodMonth], 2)
                else
                    pv.[NrOfLockedPeriods]
            end
        ,[Attribute1] = case 
							when pv.[Type] = 8 
								then isnull(pv.[Attribute1], pv.[PeriodMonth])
							else null
						end
        ,[Attribute2] = pv.[Name]
		,[Attribute3] = null
		,[IsActiveBudget] = 1
		,[IsActivePrognos] = 1
		,[PreviousBudgetID] = originVersion.[ID]
		,[FCVersionCategoryID] = @FCCategoryID
    from
        [INSIKT_METROLIT_SYS].[dbo].[FCVersion] pv
            left join [INSIKT_METROLIT_SYS].[dbo].[FCVersion] originVersion on
                    originVersion.[ID] = @OriginVersionID
            left join [INSIKT_METROLIT_SYS].[dbo].[FCVersion] prevBudgetVersion on
                    prevBudgetVersion.[ID] = pv.[PreviousBudgetID]
            left join [INSIKT_METROLIT_SYS].[dbo].[FCVersion] prevPrognosVersion on
                    prevPrognosVersion.[ID] = pv.[PreviousPrognosID]
			--left join [dbo].[FCObject_FCVersion_Properties_View] properties on  ## kommenterat ut det här. Änvänds ju inte? 
			--	properties.[FCVersionID] = pv.[ID]
    where
        pv.ID = @FCVersionID


	-- Kopiera kommentarer från budget till analys om versionen stängs.
	if @Type = 1 
	begin
	declare @IsActiveBudget int
	select @IsActiveBudget = IsBudget from [INSIKT_METROLIT_SYS].dbo.FCVersion where ID = @FCVersionID
	if @IsActiveBudget = 0
		begin
			exec [insikt].[CopyCommentsFromResultatplaneringToAnalysis] @FCVersionID
		end
	end


	if @CallFromINSIKT = 1
		begin
			if @Type = 1
			begin
				EXEC [app].[StartJob] 
					@JobName = 'INSIKT_METROLIT - Processa planeringsversionsdimension'
					,@InitialWaitForJob = 1
            end
			
			SELECT 1 as Status, 'OK' as Message		
		end
END


GO
