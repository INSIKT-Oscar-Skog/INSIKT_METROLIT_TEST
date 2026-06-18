SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[GeneralLedgerTransactions](
	[batchId] [int] NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[period] [int] NOT NULL,
	[taxCode] [nvarchar](20) NOT NULL,
	[taxSystem] [nvarchar](max) NOT NULL,
	[transactionDate] [datetime] NOT NULL,
	[transactionNumber] [bigint] NOT NULL,
	[transactionType] [nvarchar](5) NOT NULL,
	[year] [int] NOT NULL,
	[accountingInformation_account] [nvarchar](10) NOT NULL,
	[accountingInformation_column1_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column1_dimValue] [nvarchar](20) NULL,
	[accountingInformation_column2_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column2_dimValue] [nvarchar](20) NULL,
	[accountingInformation_column3_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column3_dimValue] [nvarchar](20) NULL,
	[accountingInformation_column4_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column4_dimValue] [nvarchar](20) NULL,
	[accountingInformation_column5_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column5_dimValue] [nvarchar](max) NULL,
	[accountingInformation_column6_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column6_dimValue] [nvarchar](20) NULL,
	[accountingInformation_column7_attributeId] [nvarchar](20) NULL,
	[accountingInformation_column7_dimValue] [nvarchar](50) NULL,
	[categories_cat1] [nvarchar](20) NULL,
	[categories_cat2] [nvarchar](20) NULL,
	[categories_cat3] [nvarchar](20) NULL,
	[categories_cat4] [nvarchar](20) NULL,
	[categories_cat5] [nvarchar](20) NULL,
	[categories_cat6] [nvarchar](20) NULL,
	[categories_cat7] [nvarchar](20) NULL,
	[categories_dim1] [nvarchar](max) NULL,
	[categories_dim2] [nvarchar](max) NULL,
	[categories_dim3] [nvarchar](max) NULL,
	[categories_dim4] [nvarchar](max) NULL,
	[categories_dim5] [nvarchar](max) NULL,
	[categories_dim6] [nvarchar](max) NULL,
	[categories_dim7] [nvarchar](max) NULL,
	[amounts_amount] [decimal](19, 3) NOT NULL,
	[amounts_amount3] [decimal](19, 3) NOT NULL,
	[amounts_amount4] [decimal](19, 3) NOT NULL,
	[amounts_currencyAmount] [decimal](19, 3) NOT NULL,
	[amounts_currencyCode] [nvarchar](3) NOT NULL,
	[amounts_debitCreditFlag] [int] NOT NULL,
	[invoice_customerOrSupplierId] [nvarchar](20) NOT NULL,
	[invoice_externalArchiveReference] [nvarchar](max) NOT NULL,
	[invoice_externalReference] [nvarchar](128) NOT NULL,
	[invoice_invoiceNumber] [nvarchar](128) NOT NULL,
	[invoice_ledgerType] [nvarchar](20) NOT NULL,
	[additionalInformation_number] [int] NOT NULL,
	[additionalInformation_orderLineNumber] [int] NOT NULL,
	[additionalInformation_orderNumber] [bigint] NOT NULL,
	[additionalInformation_sequenceNumber] [int] NOT NULL,
	[additionalInformation_status] [nvarchar](20) NOT NULL,
	[additionalInformation_value] [decimal](9, 1) NOT NULL,
	[additionalInformation_valueDate] [datetime] NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
	[SA_RowVersion] [timestamp] NOT NULL,
	[invoice_invoiceDescription] [nvarchar](max) NULL,
 CONSTRAINT [PK_unit4_GeneralLedgerTransactions] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[transactionNumber] ASC,
	[additionalInformation_sequenceNumber] ASC,
	[lastUpdated_updatedAt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_unit4_GeneralLedgerTransactions_companyId_lastUpdated_updatedAt] ON [unit4].[GeneralLedgerTransactions]
(
	[companyId] ASC,
	[lastUpdated_updatedAt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
