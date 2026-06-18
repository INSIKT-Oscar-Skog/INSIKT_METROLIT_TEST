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
-- Ingående objekt för transaktionstabellen: [dw].[fact_Projekt_ÄTA]
-- * Indexerad vy: [dw].[fact_Projekt_ÄTA_IxSum]
--       - Index: IX_GrpSum_fact_Projekt_ÄTA_IxSum
-- * Select/Update-vy med trigger: [dw].[fact_Projekt_ÄTA_Sum]
--       - Trigger: TR_fact_Projekt_ÄTA_to_fact_Projekt_ÄTA_IxSum
--
--
-- På grund av att vyn [dw].[fact_Projekt_ÄTA_IxSum] är skapad med
-- schemabinding för att möjliggöra skapande av index på den blir det svårt att
-- ändra underliggande tabellstruktur.
--
-- För att tillfälligt ta bort schemabinding och index, använd:
-- exec app.FactSumView_Disable '[dw].[fact_Projekt_ÄTA]'
-- exec app.FactSumView_Enable '[dw].[fact_Projekt_ÄTA]'
--
-------------------------------------------------------------------------------------
--
-- Kör nedanstående för att återskapa vyn:
--
/*
exec [app].[FactSumView_Create]
    @SourceFactTable = '[dw].[fact_Projekt_ÄTA]'
    ,@DimColumns = 'FCVersionID, FCProjectID'
    ,@MeasureColumns = NULL
    ,@TargetFactIxView = '[dw].[fact_Projekt_ÄTA_IxSum]'
	,@TargetFactSumView = '[dw].[fact_Projekt_ÄTA_Sum]'
*/

-------------------------------------------------------------------------------------
-- Via triggers i Sum-vyn kan diffposter genereras i underliggande faktatabell
-- Alltså via INSERT/UPDATE/DELETE i [dw].[fact_Projekt_ÄTA_Sum]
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
	@key = N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[RowTypeID]',
	@value = 1234;

-- Skapa diffposter i underliggande faktatabell via SyncTable och Sum-vy
exec app.SyncTable
    @TargetTable = '[dw].[fact_Projekt_ÄTA_Sum]'
    ,@SourceTable= '#fact_Projekt_ÄTA'
    ,@JoinColumns = '[FCProjectID], [FCVersionID]'

*/
-------------------------------------------------------------------------------------
create view [dw].[fact_Projekt_ÄTA_Sum] as
SELECT
    [FCProjectID] = f.[FCProjectID]
    ,[FCVersionID] = f.[FCVersionID]
    ,[KontoID] = cast(null as int)
    ,[ÄTAStatusID] = cast(null as int)
    ,[ÄTABelopp] = f.[ÄTABelopp]
    ,[AuditUser] = cast(null as nvarchar(255))
    ,[AuditTime] = cast(null as datetime)
    ,[RowTypeID] = cast(null as int)
from
    [dw].[fact_Projekt_ÄTA_IxSum] f with (noexpand)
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
-- Ingående objekt för transaktionstabellen: [dw].[fact_Projekt_ÄTA]
-- * Indexerad vy: [dw].[fact_Projekt_ÄTA_IxSum]
--       - Index: IX_GrpSum_fact_Projekt_ÄTA_IxSum
-- * Select/Update-vy med trigger: [dw].[fact_Projekt_ÄTA_Sum]
--       - Trigger: TR_fact_Projekt_ÄTA_to_fact_Projekt_ÄTA_IxSum
--
--
-- På grund av att vyn [dw].[fact_Projekt_ÄTA_IxSum] är skapad med
-- schemabinding för att möjliggöra skapande av index på den blir det svårt att
-- ändra underliggande tabellstruktur.
--
-- För att tillfälligt ta bort schemabinding och index, använd:
-- exec app.FactSumView_Disable '[dw].[fact_Projekt_ÄTA]'
-- exec app.FactSumView_Enable '[dw].[fact_Projekt_ÄTA]'
--
-------------------------------------------------------------------------------------
--
-- Kör nedanstående för att återskapa vyn:
--
/*
exec [app].[FactSumView_Create]
    @SourceFactTable = '[dw].[fact_Projekt_ÄTA]'
    ,@DimColumns = 'FCVersionID, FCProjectID'
    ,@MeasureColumns = NULL
    ,@TargetFactIxView = '[dw].[fact_Projekt_ÄTA_IxSum]'
	,@TargetFactSumView = '[dw].[fact_Projekt_ÄTA_Sum]'
*/

-------------------------------------------------------------------------------------
-- Via triggers i Sum-vyn kan diffposter genereras i underliggande faktatabell
-- Alltså via INSERT/UPDATE/DELETE i [dw].[fact_Projekt_ÄTA_Sum]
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
	@key = N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[RowTypeID]',
	@value = 1234;

-- Skapa diffposter i underliggande faktatabell via SyncTable och Sum-vy
exec app.SyncTable
    @TargetTable = '[dw].[fact_Projekt_ÄTA_Sum]'
    ,@SourceTable= '#fact_Projekt_ÄTA'
    ,@JoinColumns = '[FCProjectID], [FCVersionID]'

*/
-------------------------------------------------------------------------------------
create  trigger [TR_fact_Projekt_ÄTA_to_fact_Projekt_ÄTA_IxSum] on [dw].[fact_Projekt_ÄTA_Sum]
INSTEAD OF INSERT, UPDATE, DELETE
as
begin
set nocount on
insert into [dw].[fact_Projekt_ÄTA]
(
    [FCProjectID]
    ,[FCVersionID]
    ,[KontoID]
    ,[ÄTAStatusID]
    ,[ÄTABelopp]
    ,[AuditUser]
    ,[AuditTime]
    ,[RowTypeID]
)
select
    [FCProjectID] = isnull(i.[FCProjectID], d.[FCProjectID])
    ,[FCVersionID] = isnull(i.[FCVersionID], d.[FCVersionID])
    ,[KontoID] = coalesce(i.[KontoID],cast(session_context(N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[KontoID]') as int))
    ,[ÄTAStatusID] = coalesce(i.[ÄTAStatusID],cast(session_context(N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[ÄTAStatusID]') as int))
    ,[ÄTABelopp] = nullif(isnull(i.[ÄTABelopp], 0) - isnull(d.[ÄTABelopp], 0), 0)
    ,[AuditUser] = coalesce(i.[AuditUser],cast(session_context(N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[AuditUser]') as nvarchar(255)), suser_name())
    ,[AuditTime] = coalesce(i.[AuditTime],cast(session_context(N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[AuditTime]') as datetime), getutcdate())
    ,[RowTypeID] = coalesce(i.[RowTypeID],cast(session_context(N'DEF:[dw].[fact_Projekt_ÄTA_Sum].[RowTypeID]') as int))
from
    inserted i
        full join deleted d on
            d.[FCProjectID] = i.[FCProjectID]
            and d.[FCVersionID] = i.[FCVersionID]
where
    abs( nullif(isnull(i.[ÄTABelopp], 0) - isnull(d.[ÄTABelopp], 0), 0) ) > 0.00001
end

GO
