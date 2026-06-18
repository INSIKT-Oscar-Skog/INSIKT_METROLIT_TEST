SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [insikt].[FCVersion_Inserted] 
	@EventName nvarchar(50)
	,@FCVersionID int
	,@CompanyID int = null
	,@FiscalYear int = null
	,@Type int  -- FCTYPE!!!
	,@OriginVersionID int = null
	,@FCCategoryID int = null
	,@PeriodMonth int = null
	,@PreviousBudgetID int = null
	,@PreviousPrognosID int = null
	,@UserID int = null
	,@ParentEventID int = null
AS
BEGIN
	--
	-- Uppdatera Planeringsversionsraden
	-- 	

	-- @Type tycker jag borde vara FCType i den här logiken. Detta då FCVersion kan vara olika typer (planering,projekt)
	-- 

	--declare @callfrominsikt bit = iif(@Type = 1, 1,0) -- vi kör bara den här för planeringen
	

	exec [insikt].[FCVersion_Updated] 
		@FCVersionID = @FCVersionID
		,@EventName = 'FCVersion_Updated'

	insert into [INSIKT_METROLIT_SYS].dbo.FCVersionFCTypeRelation
	(
		FCTypeID
		,FCVersionID
	)
	select FCTypeID = @Type, FCVersionID = @FCVersionID

	-- Initiera planeringsversion med siffror i dw't. Förfyll prognos med utfall och budget/prognos från föregående version.
	if @Type = 1
	begin
		exec [dbo].[ETL_Fact_Resultat_Planning_InitPlanningVersion]
			@PlanningVersionID = @FCVersionID
	end
	if @Type = 2
	begin
		select 1 -- Projekt jiddret.
	end
	
	-- Skapa kommentarslänkar till föregående planeringsversion.
	-- Kommenterat ut det här just nu vid test av create_fcversion_månadsprognos
	--exec [insikt].[LinkBudgetCommentsPerVersion]

	SELECT 1 as Status, 'Version skapad' as Message
END
GO
