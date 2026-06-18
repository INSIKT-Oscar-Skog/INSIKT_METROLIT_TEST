SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders](
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
	[SA_SendStatusId] [int] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[currencyCode] [nvarchar](20) NULL,
	[externalReference] [nvarchar](100) NULL,
	[externalOrderId] [nvarchar](100) NULL,
	[orderDate] [datetime] NULL,
	[orderNumber] [int] NULL,
	[orderType] [nvarchar](20) NULL,
	[customerId] [nvarchar](20) NULL,
	[accountable] [nvarchar](100) NULL,
	[responsible] [nvarchar](100) NULL,
	[salesPerson] [nvarchar](100) NULL,
	[transactionType] [nvarchar](100) NULL,
	[invoicing_customerAddressId] [nvarchar](250) NULL,
	[invoicing_customerInvoiceAddress] [nvarchar](100) NULL,
	[invoicing_invoiceRecipientId] [nvarchar](50) NULL,
	[invoicing_headerText] [nvarchar](1000) NULL,
	[invoicing_footerText] [nvarchar](1000) NULL,
	[invoicing_paymentMethod] [nvarchar](50) NULL,
	[invoicing_paymentTerms] [nvarchar](50) NULL,
	[invoicing_paymentTermsDescription] [nvarchar](100) NULL,
	[invoicing_text1] [nvarchar](100) NULL,
	[invoicing_text2] [nvarchar](100) NULL,
	[invoicing_text3] [nvarchar](100) NULL,
	[invoicing_text4] [nvarchar](100) NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders] PRIMARY KEY CLUSTERED 
(
	[SA_SendSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
