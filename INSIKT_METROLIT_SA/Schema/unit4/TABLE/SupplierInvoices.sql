SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[SupplierInvoices](
	[amount] [decimal](19, 3) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[invoiceDate] [datetime] NOT NULL,
	[invoiceNumber] [nvarchar](150) NOT NULL,
	[orderNumber] [nvarchar](150) NOT NULL,
	[paidAmount] [decimal](19, 1) NOT NULL,
	[remainingAmount] [decimal](19, 3) NOT NULL,
	[supplierId] [nvarchar](25) NOT NULL,
	[transactionDate] [datetime] NOT NULL,
	[transactionNumber] [bigint] NOT NULL,
 CONSTRAINT [PK_unit4_SupplierInvoices] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[invoiceNumber] ASC,
	[supplierId] ASC,
	[transactionNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
