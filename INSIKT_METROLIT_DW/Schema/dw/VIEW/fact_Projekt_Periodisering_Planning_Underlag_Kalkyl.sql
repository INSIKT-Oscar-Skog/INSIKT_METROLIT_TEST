SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [dw].[fact_Projekt_Periodisering_Planning_Underlag_Kalkyl] as
with facttable as
(
    select
        [FCProjectID] = f.FCProjectID
        ,[FCVersionID] = f.FCVersionID
        ,[Kalkyl] = f.Kalkyl
        -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
        ,[KontoID] = f.KontoID
        ,[NrOfIncUpdateRows] = f.NrOfIncUpdateRows
    from dw.fact_Projekt_Planning_Sum f

	-- union all
	-- select 
	-- 	[FCProjectID] = f.FCProjectID
	-- 	,[FCVersionID] = f.FCVersionID
	-- 	,[Kalkyl] = 0 
    --     -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
	-- 	,[KontoID] = f.KontoID
	-- 	,[NrOfIncUpdateRows] = 0
	-- 	--select * 
	-- from dw.fact_Projekt_Periodisering_Planning_Underlag_Utfall f 

    -- -- I de fall man plockar bort samtliga kalkyl och utfallsposter från ett projekt så måste vi läsa in rader som har periodisering för att kunna plocka bort dem
    -- union all
    -- select
    --     [FCProjectID] = f.FCProjectID
    --     ,[FCVersionID] = f.FCVersionID
    --     ,[Kalkyl] = 0
    --     -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
    --     ,[KontoID] = f.KontoID
    --     ,[NrOfIncUpdateRows] = 0
    -- from dw.fact_Projekt_Periodisering_Planning_Calc f
    -- group by 
    --     f.FCProjectID
    --     ,f.FCVersionID
    --     ,f.KontoID

    -- -- I de fall man plockar bort samtliga kalkyl och utfallsposter från ett projekt så måste vi läsa in rader som har periodisering för att kunna plocka bort dem
    -- union all
    -- select
    --     [FCProjectID] = f.FCProjectID
    --     ,[FCVersionID] = f.FCVersionID
    --     ,[Kalkyl] = 0
    --     -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
    --     ,[KontoID] = f.KontoID
    --     ,[NrOfIncUpdateRows] = 0
    -- from dw.fact_Projekt_Periodisering_Planning_Sum f
        
)
select
    [FCProjectID] = f.FCProjectID
    ,[FCVersionID] = f.FCVersionID
    -- FLER KODDELAR: Om periodisering ska ske på fler koddelar läggs de till här
    ,[KontoID] = f.KontoID
    ,[Kalkyl] = sum(f.Kalkyl)
    ,[NrOfIncUpdateRows] = sum(f.NrOfIncUpdateRows)
from facttable f
group by
    f.FCProjectID
    ,f.FCVersionID
    ,f.KontoID


GO
