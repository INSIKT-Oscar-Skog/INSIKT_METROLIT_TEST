SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[CustomerInvoices](
	[amount] [int] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[customerId] [nvarchar](20) NOT NULL,
	[invoiceDate] [datetime] NOT NULL,
	[invoiceNumber] [nvarchar](50) NOT NULL,
	[paidAmount] [int] NOT NULL,
	[remainingAmount] [int] NOT NULL,
	[transactionDate] [nvarchar](50) NOT NULL,
	[transactionNumber] [int] NOT NULL,
 CONSTRAINT [PK_unit4_CustomerInvoices] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[customerId] ASC,
	[invoiceNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
