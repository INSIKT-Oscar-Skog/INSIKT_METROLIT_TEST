SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_Response_orderLines_glAnalysis](
	[SA_BatchID] [int] NOT NULL,
	[orderLineNumber] [int] NOT NULL,
	[account] [nvarchar](20) NOT NULL,
	[accounting_dim1_attributeId] [nvarchar](20) NULL,
	[accounting_dim1_attributeIdDescription] [nvarchar](max) NULL,
	[accounting_dim1_dimValue] [nvarchar](20) NULL,
	[accounting_dim1_dimValueDescription] [nvarchar](max) NULL,
	[accounting_dim2_attributeId] [nvarchar](20) NULL,
	[accounting_dim2_attributeIdDescription] [nvarchar](20) NULL,
	[accounting_dim2_dimValue] [nvarchar](20) NULL,
	[accounting_dim2_dimValueDescription] [nvarchar](max) NULL,
	[accounting_dim4_attributeId] [nvarchar](20) NULL,
	[accounting_dim4_attributeIdDescription] [nvarchar](max) NULL,
	[accounting_dim4_dimValue] [nvarchar](20) NULL,
	[accounting_dim4_dimValueDescription] [nvarchar](max) NULL,
	[accounting_dim7_attributeId] [nvarchar](20) NULL,
	[accounting_dim7_attributeIdDescription] [nvarchar](max) NULL,
	[accounting_dim7_dimValue] [nvarchar](20) NULL,
	[accounting_dim7_dimValueDescription] [nvarchar](max) NULL,
	[amount] [int] NOT NULL,
	[currencyCode] [nvarchar](20) NOT NULL,
	[lineNumber] [int] NOT NULL,
	[orderNumber] [int] NOT NULL,
	[percentageSplit] [int] NOT NULL,
	[sequenceNumber] [int] NOT NULL,
	[splitCurrencyAmount] [int] NOT NULL,
	[taxCode] [nvarchar](20) NOT NULL,
	[taxSystem] [nvarchar](20) NOT NULL,
	[workflowStatus] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_Response_orderLines_glAnalysis] PRIMARY KEY CLUSTERED 
(
	[SA_BatchID] ASC,
	[orderLineNumber] ASC,
	[lineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
