SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_Response_orderLines](
	[SA_BatchID] [int] NOT NULL,
	[accountingTemplate] [nvarchar](20) NOT NULL,
	[amount] [int] NOT NULL,
	[backToBackOrderNumber] [int] NOT NULL,
	[backToBackOrderPriority] [nvarchar](20) NOT NULL,
	[baseUnit] [nvarchar](20) NOT NULL,
	[currencyAmount] [int] NOT NULL,
	[currencyCode] [nvarchar](20) NOT NULL,
	[distributionKey] [int] NOT NULL,
	[flag] [nvarchar](20) NOT NULL,
	[isAmountUseProduct] [bit] NOT NULL,
	[isBackToBackOrderUsedOnLine] [bit] NOT NULL,
	[isCustomerAddressUsedOnBackToBackOrder] [bit] NOT NULL,
	[isIncludedInOrderDiscount] [bit] NOT NULL,
	[lineDeliveryDate] [datetime] NOT NULL,
	[lineDeliveryDescription] [datetime] NOT NULL,
	[lineDiscount] [int] NOT NULL,
	[lineDiscountCode] [nvarchar](20) NOT NULL,
	[lineDiscountPercent] [int] NOT NULL,
	[lineNumber] [int] NOT NULL,
	[linePeriod] [int] NOT NULL,
	[orderDiscount] [int] NOT NULL,
	[orderExchangeRate] [int] NOT NULL,
	[price] [int] NOT NULL,
	[priceGroup] [nvarchar](20) NOT NULL,
	[productCode] [nvarchar](20) NOT NULL,
	[productDescription] [nvarchar](max) NOT NULL,
	[productGroup] [nvarchar](20) NOT NULL,
	[productId] [int] NOT NULL,
	[productText] [nvarchar](20) NOT NULL,
	[quantity] [int] NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[statusDescription] [nvarchar](20) NOT NULL,
	[taxAmount] [int] NOT NULL,
	[taxCurrencyAmount] [int] NOT NULL,
	[taxPercent] [int] NOT NULL,
	[totalAmount] [int] NOT NULL,
	[totalCurrencyAmount] [int] NOT NULL,
	[unit] [nvarchar](20) NOT NULL,
	[unitDescription] [nvarchar](20) NOT NULL,
	[unitPrice] [int] NOT NULL,
	[updated_updatedAt] [datetime] NOT NULL,
	[updated_updatedBy] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_Response_orderLines] PRIMARY KEY CLUSTERED 
(
	[SA_BatchID] ASC,
	[lineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
