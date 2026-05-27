-------------------------------------------------------------------------------------
-- OBS!
-------------------------------------------------------------------------------------
-- Denna vy är automatiskt genererad av [app].[FactSumView_Create]
-- Ev. ändringar kan skrivas över.
-------------------------------------------------------------------------------------
--
-- Detta är en del av ett ramverk för att underlätta och snabba upp group by/sum av
-- en transaktionsfaktatabell samt att ge möjlighet att generera ändringstransaktioner
-- genom att möjlig göra insert/update på den grupperade vyn.
--
--
-- Ingående objekt för transaktionstabellen: dw.fact_Projekt_Projektkalkyl_Periodisering_Planning
-- * Indexerad vy: [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum]
--       - Index: IX_GrpSum_fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum
-- * Select/Update-vy med trigger: [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum]
--       - Trigger: TR_fact_Projekt_Projektkalkyl_Periodisering_Planning_to_fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum
--
--
-- På grund av att vyn [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum] är skapad med
-- schemabinding för att möjliggöra skapande av index på den blir det svårt att
-- ändra underliggande tabellstruktur.
--
-- För att tillfälligt ta bort schemabinding och index, använd:
-- exec app.FactSumView_Disable 'dw.fact_Projekt_Projektkalkyl_Periodisering_Planning'
-- exec app.FactSumView_Enable 'dw.fact_Projekt_Projektkalkyl_Periodisering_Planning'
--
-------------------------------------------------------------------------------------
--
-- Kör nedanstående för att återskapa vyn:
--
/*
exec [app].[FactSumView_Create]
    @SourceFactTable = 'dw.fact_Projekt_Projektkalkyl_Periodisering_Planning'
    ,@DimColumns = NULL
    ,@MeasureColumns = 'Periodiseringsmetod,Startdatum,Slutdatum'
    ,@TargetFactIxView = '[dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum]'
	,@TargetFactSumView = '[dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum]'
*/

-------------------------------------------------------------------------------------
-- Via triggers i Sum-vyn kan diffposter genereras i underliggande faktatabell
-- Alltså via INSERT/UPDATE/DELETE i [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum]
--
-- Proceduren app.SyncTable fungerar väldigt bra för att underlätta dessa operation:
-- Ex:
/*
--
-- Sätt defaultvärden på icke-dimensions/measures-kolumner. Dessa sessionsvariabler påverkar sum-vyns-trigger.
-- Om motsvarande kolumn även finns i @SourceTable så används det värdet i första hand (obs! går ej att sätta vid delete).
--

-- Defaultvärde på RowTypeID
exec sys.sp_set_session_context 
	@key = N'DEF:[dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum].[RowTypeID]',
	@value = 1234;

-- Skapa diffposter i underliggande faktatabell via SyncTable och Sum-vy
exec app.SyncTable
    @TargetTable = '[dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_Sum]'
    ,@SourceTable= '#fact_Projekt_Projektkalkyl_Periodisering_Planning'
    ,@JoinColumns = '[FCProjectID], [FCVersionID], [KontoID]'

*/
-------------------------------------------------------------------------------------
create view [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_IxSum] with schemabinding as
SELECT
    [FCProjectID] = f.[FCProjectID]
    ,[FCVersionID] = f.[FCVersionID]
    ,[KontoID] = f.[KontoID]
    ,[Periodiseringsmetod] = sum(isnull(f.[Periodiseringsmetod], 0))
    ,[Startdatum] = sum(isnull(f.[Startdatum], 0))
    ,[Slutdatum] = sum(isnull(f.[Slutdatum], 0))
    ,[NrOfIncUpdateRows] = sum(cast(f.[IncUpdate] as int))
    ,[RowCnt] = count_big(*)
from
    dw.fact_Projekt_Projektkalkyl_Periodisering_Planning f
group by
    f.[FCProjectID]
    ,f.[FCVersionID]
    ,f.[KontoID]
