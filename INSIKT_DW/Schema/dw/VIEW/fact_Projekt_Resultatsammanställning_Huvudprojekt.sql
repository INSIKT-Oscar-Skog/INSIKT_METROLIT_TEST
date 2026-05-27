CREATE VIEW dw.fact_Projekt_Resultatsammanställning_Huvudprojekt AS

WITH SenasteVersionPerHuvudprojekt AS
(
    SELECT
        bp.HuvudFCProjectID
        ,MaxVersion = MAX(t.FCVersionID)
    FROM dw.fact_Projekt_Resultatsammanställning_sum t
        INNER JOIN dw.base_FCProject bp ON
            bp.FCProjectID = t.FCProjectID
    WHERE
        bp.HuvudFCProjectID IS NOT NULL
    GROUP BY
        bp.HuvudFCProjectID
),
UnderprojektPaSenasteVersion AS
(
    SELECT
        t.FCProjectID
        ,t.ResultatsammanställningID
        ,t.RSBelopp
        ,bp.HuvudFCProjectID
    FROM dw.fact_Projekt_Resultatsammanställning_sum t
        INNER JOIN dw.base_FCProject bp ON
            bp.FCProjectID = t.FCProjectID
        INNER JOIN SenasteVersionPerHuvudprojekt sv ON
            sv.HuvudFCProjectID = bp.HuvudFCProjectID
            AND sv.MaxVersion   = t.FCVersionID
    WHERE
        bp.HuvudFCProjectID IS NOT NULL
)
SELECT
    HuvudFCProjectID            AS FCProjectID
    ,FCVersionID                = 1007
    ,ResultatsammanställningID
    ,RSBelopp                   = SUM(RSBelopp)
    ,AuditTime                  = GETDATE()
    ,IncUpdate                  = 1
    ,ExistsInWriteTable         = 0
    ,RowTypeID                  = 602
FROM UnderprojektPaSenasteVersion
WHERE ResultatsammanställningID <> 1
GROUP BY
    HuvudFCProjectID
    ,ResultatsammanställningID

UNION ALL

SELECT
    u.HuvudFCProjectID
    ,FCVersionID                = 1007
    ,ResultatsammanställningID  = 1
    ,RSBelopp                   = ISNULL(huvud.Kontraktsumma, 0)
    ,AuditTime                  = GETDATE()
    ,IncUpdate                  = 1
    ,ExistsInWriteTable         = 0
    ,RowTypeID                  = 602
FROM UnderprojektPaSenasteVersion u
    INNER JOIN dw.base_FCProject huvud ON
        huvud.FCProjectID = u.HuvudFCProjectID
WHERE u.ResultatsammanställningID = 1
GROUP BY
    u.HuvudFCProjectID
    ,huvud.Kontraktsumma;
