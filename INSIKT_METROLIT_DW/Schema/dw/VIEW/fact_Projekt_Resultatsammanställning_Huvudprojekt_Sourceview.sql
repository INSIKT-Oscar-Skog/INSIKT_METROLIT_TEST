SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt_Sourceview] AS


WITH UnderprojektAllaVersioner AS
(
    SELECT
        t.FCProjectID
        ,t.FCVersionID
        ,t.ResultatsammanställningID
        ,t.RSBelopp
        ,bp.HuvudFCProjectID
    FROM dw.fact_Projekt_Resultatsammanställning_sum t
        INNER JOIN dw.base_FCProject bp ON
            bp.FCProjectID = t.FCProjectID
    WHERE
        bp.HuvudFCProjectID IS NOT NULL
),
RåRader AS
(
    SELECT
        HuvudFCProjectID        AS FCProjectID
        ,FCVersionID
        ,ResultatsammanställningID
        ,RSBelopp               = SUM(RSBelopp)
    FROM UnderprojektAllaVersioner
    WHERE ResultatsammanställningID NOT IN (1, 6, 9, 10, 11, 12, 13, 14)
    GROUP BY
        HuvudFCProjectID
        ,FCVersionID
        ,ResultatsammanställningID
),
KontraktsummaRader AS
(
    SELECT DISTINCT
        u.HuvudFCProjectID      AS FCProjectID
        ,u.FCVersionID
        ,1                      AS ResultatsammanställningID
        ,ISNULL(huvud.Kontraktsumma, 0) AS RSBelopp
    FROM UnderprojektAllaVersioner u
        INNER JOIN dw.base_FCProject huvud ON
            huvud.FCProjectID = u.HuvudFCProjectID
    WHERE u.ResultatsammanställningID = 1
),
Aggregerat AS
(
    SELECT
        r.FCProjectID
        ,r.FCVersionID
        ,PrognosSlutintakt  = SUM(CASE WHEN r.ResultatsammanställningID IN (2,3,4,5) THEN r.RSBelopp ELSE 0 END)
                            + ISNULL(MAX(k.RSBelopp), 0)
        ,PrognosSlutkostad  = SUM(CASE WHEN r.ResultatsammanställningID IN (7,8)     THEN r.RSBelopp ELSE 0 END)
    FROM RåRader r
        LEFT JOIN KontraktsummaRader k ON
            k.FCProjectID   = r.FCProjectID
            AND k.FCVersionID = r.FCVersionID
    GROUP BY
        r.FCProjectID
        ,r.FCVersionID
),
-- Lägg till LAG för att hämta föregående versions slutintäkt och TB1
AggregatatMedFöregående AS
(
    SELECT
        FCProjectID
        ,FCVersionID
        ,PrognosSlutintakt
        ,PrognosSlutkostad
        ,TB1                        = PrognosSlutintakt - PrognosSlutkostad
        ,FöregåendeSlutintakt       = LAG(PrognosSlutintakt) OVER (PARTITION BY FCProjectID ORDER BY FCVersionID)
        ,FöregåendeTB1              = LAG(PrognosSlutintakt - PrognosSlutkostad) OVER (PARTITION BY FCProjectID ORDER BY FCVersionID)
    FROM Aggregerat
),
BeräknadeRader AS
(
    -- ID 6: Prognos slutintäkt
    SELECT FCProjectID, FCVersionID, 6  AS ResultatsammanställningID, PrognosSlutintakt                 AS RSBelopp FROM AggregatatMedFöregående
    UNION ALL
    -- ID 9: Prognos slutkostnad
    SELECT FCProjectID, FCVersionID, 9,  PrognosSlutkostad                                                           FROM AggregatatMedFöregående
    UNION ALL
    -- ID 10: Prognostiserat resultat (TB1)
    SELECT FCProjectID, FCVersionID, 10, TB1                                                                         FROM AggregatatMedFöregående
    UNION ALL
    -- ID 11: Prognostiserad marginal % (TG1)
    SELECT FCProjectID, FCVersionID, 11,
        CASE
            WHEN PrognosSlutintakt <> 0
            THEN 100.0 * TB1 / PrognosSlutintakt
            ELSE NULL
        END
    FROM AggregatatMedFöregående
    UNION ALL
    -- ID 12: Föregående prognos (slutintäkt) = ID 6 föregående version
    SELECT FCProjectID, FCVersionID, 12, FöregåendeSlutintakt                                                        FROM AggregatatMedFöregående
    UNION ALL
    -- ID 13: Förändring mot föregående prognos = ID 6 nu - ID 6 föregående
    SELECT FCProjectID, FCVersionID, 13, PrognosSlutintakt - FöregåendeSlutintakt                                    FROM AggregatatMedFöregående
    UNION ALL
    -- ID 14: Förändring TB1 mot föregående prognos = TB1 nu - TB1 föregående
    SELECT FCProjectID, FCVersionID, 14, TB1 - FöregåendeTB1                                                         FROM AggregatatMedFöregående
)
SELECT FCProjectID, FCVersionID, ResultatsammanställningID, RSBelopp FROM RåRader
UNION ALL
SELECT FCProjectID, FCVersionID, ResultatsammanställningID, RSBelopp FROM KontraktsummaRader
UNION ALL
SELECT FCProjectID, FCVersionID, ResultatsammanställningID, RSBelopp FROM BeräknadeRader;

GO
