SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_OrderLines_GLAnalysis](
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
	[orderLineNumber] [int] NOT NULL,
	[transactionNumber] [int] NULL,
	[transactionType] [nvarchar](20) NULL,
	[splitCurrencyAmount] [int] NULL,
	[currencyCode] [nvarchar](20) NULL,
	[orderNumber] [int] NOT NULL,
	[lineNumber] [int] NOT NULL,
	[sequenceNumber] [int] NULL,
	[workflowStatus] [nvarchar](20) NULL,
	[account] [nvarchar](20) NULL,
	[amount] [int] NULL,
	[percentageSplit] [int] NULL,
	[taxCode] [nvarchar](20) NULL,
	[taxSystem] [nvarchar](50) NULL,
	[accounting_dim1_attributeId] [nvarchar](50) NULL,
	[accounting_dim1_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim1_dimValue] [nvarchar](50) NULL,
	[accounting_dim1_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim2_attributeId] [nvarchar](50) NULL,
	[accounting_dim2_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim2_dimValue] [nvarchar](50) NULL,
	[accounting_dim2_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim3_attributeId] [nvarchar](50) NULL,
	[accounting_dim3_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim3_dimValue] [nvarchar](50) NULL,
	[accounting_dim3_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim4_attributeId] [nvarchar](50) NULL,
	[accounting_dim4_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim4_dimValue] [nvarchar](50) NULL,
	[accounting_dim4_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim5_attributeId] [nvarchar](50) NULL,
	[accounting_dim5_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim5_dimValue] [nvarchar](50) NULL,
	[accounting_dim5_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim6_attributeId] [nvarchar](50) NULL,
	[accounting_dim6_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim6_dimValue] [nvarchar](50) NULL,
	[accounting_dim6_dimValueDescription] [nvarchar](1000) NULL,
	[accounting_dim7_attributeId] [nvarchar](50) NULL,
	[accounting_dim7_attributeIdDescription] [nvarchar](1000) NULL,
	[accounting_dim7_dimValue] [nvarchar](50) NULL,
	[accounting_dim7_dimValueDescription] [nvarchar](1000) NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_OrderLines_GLAnalysis] PRIMARY KEY CLUSTERED 
(
	[SA_SendSourceId] ASC,
	[orderNumber] ASC,
	[lineNumber] ASC,
	[orderLineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
