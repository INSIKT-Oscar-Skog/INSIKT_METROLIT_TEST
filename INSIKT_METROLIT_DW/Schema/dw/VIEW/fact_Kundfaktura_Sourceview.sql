SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dw].[fact_Kundfaktura_Sourceview]
AS
SELECT
     [companyId]
    ,[invoice_customerId]
    ,[invoice_invoiceNumber]
    ,[projectId]
    ,[invoice_orderNumber]
    ,[externalOrderId]
    ,TRY_CONVERT(datetime, LEFT([invoice_dueDate], 23)) AS [Förfallodatum]
    ,TRY_CONVERT(datetime, LEFT([invoice_valueDate], 23)) AS [Fakturadatum]
    ,CAST(0 AS bit)              AS [ÄrBetald]
    ,[amounts_remainingAmount]   AS [Belopp]
    ,[taxAmount] AS [Moms]
FROM [INSIKT_METROLIT_SA].[unit4].[Projektreskontra]
WHERE projectId <> ''

UNION ALL

SELECT
     [companyId]
    ,[invoice_customerId]
    ,[invoice_invoiceNumber]
    ,[projectId]
    ,[invoice_orderNumber]
    ,[externalOrderId]
    ,TRY_CONVERT(datetime, LEFT([invoice_dueDate], 23)) AS [Förfallodatum]
    ,TRY_CONVERT(datetime, LEFT([invoice_valueDate], 23)) AS [Fakturadatum]
    ,CAST(1 AS bit)              AS [ÄrBetald]
    ,[amounts_amount]            AS [Belopp]
    ,[taxAmount] AS [Moms]
FROM [INSIKT_METROLIT_SA].[unit4].[ProjektreskontraBetald];

GO
