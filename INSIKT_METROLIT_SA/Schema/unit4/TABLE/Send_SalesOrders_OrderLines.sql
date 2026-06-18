SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_OrderLines](
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
	[invoiced] [int] NULL,
	[orderNumber] [int] NOT NULL,
	[postedInvoiceAmount] [int] NULL,
	[unitsReserved] [int] NULL,
	[returnedAmount] [int] NULL,
	[returnedUnits] [int] NULL,
	[invoicedQuantity] [int] NULL,
	[transactionNumber] [int] NULL,
	[transactionType] [nvarchar](20) NULL,
	[amountDelivered] [int] NULL,
	[deliveredNumber] [int] NULL,
	[amount] [int] NULL,
	[isAmountUseProduct] [bit] NULL,
	[productGroup] [nvarchar](50) NULL,
	[productId] [int] NULL,
	[currencyCode] [nvarchar](20) NULL,
	[isIncludedInOrderDiscount] [bit] NULL,
	[lineDiscount] [int] NULL,
	[orderExchangeRate] [decimal](18, 6) NULL,
	[flag] [nvarchar](20) NULL,
	[baseUnit] [nvarchar](20) NULL,
	[lineNumber] [int] NOT NULL,
	[orderDiscount] [int] NULL,
	[linePeriod] [int] NULL,
	[taxAmount] [int] NULL,
	[taxCurrencyAmount] [int] NULL,
	[totalCurrencyAmount] [int] NULL,
	[totalAmount] [int] NULL,
	[taxPercent] [int] NULL,
	[unitDescription] [nvarchar](20) NULL,
	[unitPrice] [int] NULL,
	[distributionKey] [int] NULL,
	[productCode] [nvarchar](20) NULL,
	[productDescription] [nvarchar](max) NULL,
	[currencyAmount] [int] NULL,
	[lineDiscountPercent] [int] NULL,
	[lineDeliveryDate] [datetime] NULL,
	[status] [nvarchar](20) NULL,
	[backToBackOrderPriority] [nvarchar](20) NULL,
	[price] [int] NULL,
	[productText] [nvarchar](1000) NULL,
	[quantity] [int] NULL,
	[unit] [nvarchar](20) NULL,
	[statusDescription] [nvarchar](1000) NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_OrderLines] PRIMARY KEY CLUSTERED 
(
	[SA_SendSourceId] ASC,
	[orderNumber] ASC,
	[lineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
