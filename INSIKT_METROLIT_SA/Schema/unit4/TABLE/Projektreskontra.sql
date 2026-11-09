SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Projektreskontra](
	[companyId] [nvarchar](2) NOT NULL,
	[invoice_customerId] [nvarchar](50) NOT NULL,
	[invoice_invoiceNumber] [nvarchar](50) NOT NULL,
	[amounts_remainingAmount] [int] NOT NULL,
	[projectId] [nvarchar](50) NOT NULL,
	[invoice_orderNumber] [nvarchar](50) NOT NULL,
	[externalOrderId] [nvarchar](50) NOT NULL,
	[invoice_dueDate] [nvarchar](50) NOT NULL,
	[invoice_valueDate] [nvarchar](50) NOT NULL,
	[taxAmount] [int] NOT NULL,
 CONSTRAINT [PK_unit4_Projektreskontra] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[invoice_customerId] ASC,
	[invoice_invoiceNumber] ASC,
	[projectId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
