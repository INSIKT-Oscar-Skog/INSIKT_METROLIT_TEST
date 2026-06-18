SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
-- Ingående objekt för transaktionstabellen: [dw].[fact_Projekt_Utfall]
-- * Indexerad vy: [dw].[fact_Projekt_Utfall_IxSum]
--       - Index: IX_GrpSum_fact_Projekt_Utfall_IxSum
-- * Select/Update-vy med trigger: [dw].[fact_Projekt_Utfall_Sum]
--       - Trigger: TR_fact_Projekt_Utfall_to_fact_Projekt_Utfall_IxSum
--
--
-- På grund av att vyn [dw].[fact_Projekt_Utfall_IxSum] är skapad med
-- schemabinding för att möjliggöra skapande av index på den blir det svårt att
-- ändra underliggande tabellstruktur.
--
-- För att tillfälligt ta bort schemabinding och index, använd:
-- exec app.FactSumView_Disable '[dw].[fact_Projekt_Utfall]'
-- exec app.FactSumView_Enable '[dw].[fact_Projekt_Utfall]'
--
-------------------------------------------------------------------------------------
--
-- Kör nedanstående för att återskapa vyn:
--
/*
exec [app].[FactSumView_Create]
    @SourceFactTable = '[dw].[fact_Projekt_Utfall]'
    ,@DimColumns = 'FCProjectID'
    ,@MeasureColumns = NULL
    ,@TargetFactIxView = '[dw].[fact_Projekt_Utfall_IxSum]'
	,@TargetFactSumView = '[dw].[fact_Projekt_Utfall_Sum]'
*/

-------------------------------------------------------------------------------------
-- Via triggers i Sum-vyn kan diffposter genereras i underliggande faktatabell
-- Alltså via INSERT/UPDATE/DELETE i [dw].[fact_Projekt_Utfall_Sum]
--
-- Proceduren app.SyncTable fungerar väldigt bra för att underlätta dessa operation:
-- Ex:
/*
--
-- Sätt defaultvärden på icke-dimensions/measures-kolumner. Dessa sessionsvariabler påverkar sum-vyns-trigger.
-- Om motsvarande kolumn även finns i @SourceTable så används det värdet i första hand (obs! går ej att sätta vid delete).
--

-- Defaultvärde på MonthID
exec sys.sp_set_session_context 
	@key = N'DEF:[dw].[fact_Projekt_Utfall_Sum].[MonthID]',
	@value = 1234;

-- Skapa diffposter i underliggande faktatabell via SyncTable och Sum-vy
exec app.SyncTable
    @TargetTable = '[dw].[fact_Projekt_Utfall_Sum]'
    ,@SourceTable= '#fact_Projekt_Utfall'
    ,@JoinColumns = '[FCProjectID]'

*/
-------------------------------------------------------------------------------------
create view [dw].[fact_Projekt_Utfall_Sum] as
SELECT
    [FCProjectID] = f.[FCProjectID]
    ,[ProjektID] = cast(null as int)
    ,[MonthID] = cast(null as int)
    ,[KontoID] = cast(null as int)
    ,[Amount] = f.[Amount]
from
    [dw].[fact_Projekt_Utfall_IxSum] f with (noexpand)
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
-- Ingående objekt för transaktionstabellen: [dw].[fact_Projekt_Utfall]
-- * Indexerad vy: [dw].[fact_Projekt_Utfall_IxSum]
--       - Index: IX_GrpSum_fact_Projekt_Utfall_IxSum
-- * Select/Update-vy med trigger: [dw].[fact_Projekt_Utfall_Sum]
--       - Trigger: TR_fact_Projekt_Utfall_to_fact_Projekt_Utfall_IxSum
--
--
-- På grund av att vyn [dw].[fact_Projekt_Utfall_IxSum] är skapad med
-- schemabinding för att möjliggöra skapande av index på den blir det svårt att
-- ändra underliggande tabellstruktur.
--
-- För att tillfälligt ta bort schemabinding och index, använd:
-- exec app.FactSumView_Disable '[dw].[fact_Projekt_Utfall]'
-- exec app.FactSumView_Enable '[dw].[fact_Projekt_Utfall]'
--
-------------------------------------------------------------------------------------
--
-- Kör nedanstående för att återskapa vyn:
--
/*
exec [app].[FactSumView_Create]
    @SourceFactTable = '[dw].[fact_Projekt_Utfall]'
    ,@DimColumns = 'FCProjectID'
    ,@MeasureColumns = NULL
    ,@TargetFactIxView = '[dw].[fact_Projekt_Utfall_IxSum]'
	,@TargetFactSumView = '[dw].[fact_Projekt_Utfall_Sum]'
*/

-------------------------------------------------------------------------------------
-- Via triggers i Sum-vyn kan diffposter genereras i underliggande faktatabell
-- Alltså via INSERT/UPDATE/DELETE i [dw].[fact_Projekt_Utfall_Sum]
--
-- Proceduren app.SyncTable fungerar väldigt bra för att underlätta dessa operation:
-- Ex:
/*
--
-- Sätt defaultvärden på icke-dimensions/measures-kolumner. Dessa sessionsvariabler påverkar sum-vyns-trigger.
-- Om motsvarande kolumn även finns i @SourceTable så används det värdet i första hand (obs! går ej att sätta vid delete).
--

-- Defaultvärde på MonthID
exec sys.sp_set_session_context 
	@key = N'DEF:[dw].[fact_Projekt_Utfall_Sum].[MonthID]',
	@value = 1234;

-- Skapa diffposter i underliggande faktatabell via SyncTable och Sum-vy
exec app.SyncTable
    @TargetTable = '[dw].[fact_Projekt_Utfall_Sum]'
    ,@SourceTable= '#fact_Projekt_Utfall'
    ,@JoinColumns = '[FCProjectID]'

*/
-------------------------------------------------------------------------------------
create  trigger [TR_fact_Projekt_Utfall_to_fact_Projekt_Utfall_IxSum] on [dw].[fact_Projekt_Utfall_Sum]
INSTEAD OF INSERT, UPDATE, DELETE
as
begin
set nocount on
insert into [dw].[fact_Projekt_Utfall]
(
    [FCProjectID]
    ,[ProjektID]
    ,[MonthID]
    ,[KontoID]
    ,[Amount]
)
select
    [FCProjectID] = isnull(i.[FCProjectID], d.[FCProjectID])
    ,[ProjektID] = coalesce(i.[ProjektID],cast(session_context(N'DEF:[dw].[fact_Projekt_Utfall_Sum].[ProjektID]') as int))
    ,[MonthID] = coalesce(i.[MonthID],cast(session_context(N'DEF:[dw].[fact_Projekt_Utfall_Sum].[MonthID]') as int))
    ,[KontoID] = coalesce(i.[KontoID],cast(session_context(N'DEF:[dw].[fact_Projekt_Utfall_Sum].[KontoID]') as int))
    ,[Amount] = nullif(isnull(i.[Amount], 0) - isnull(d.[Amount], 0), 0)
from
    inserted i
        full join deleted d on
            d.[FCProjectID] = i.[FCProjectID]
where
    abs( nullif(isnull(i.[Amount], 0) - isnull(d.[Amount], 0), 0) ) > 0.00001
end

GO
