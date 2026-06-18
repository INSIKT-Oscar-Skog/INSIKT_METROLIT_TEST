SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Products](
	[alias] [nvarchar](20) NOT NULL,
	[articleId] [int] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[forPurchase] [bit] NOT NULL,
	[forSale] [bit] NOT NULL,
	[gtin] [nvarchar](20) NOT NULL,
	[includeInOrderDiscount] [bit] NOT NULL,
	[inventoryInformation_averageStockValue] [int] NOT NULL,
	[inventoryInformation_isDummyProduct] [bit] NOT NULL,
	[inventoryInformation_isSplitIntoSerialNumbers] [bit] NOT NULL,
	[inventoryInformation_isStocked] [bit] NOT NULL,
	[inventoryInformation_lastAutoPurchaseGen] [nvarchar](50) NOT NULL,
	[inventoryInformation_locationCode] [nvarchar](20) NOT NULL,
	[inventoryInformation_splitIntoBatches] [bit] NOT NULL,
	[inventoryInformation_useDateLimitOnBatch] [bit] NOT NULL,
	[inventoryInformation_volume] [int] NOT NULL,
	[inventoryInformation_warehouse] [nvarchar](20) NOT NULL,
	[inventoryInformation_weight] [int] NOT NULL,
	[isExternal] [bit] NOT NULL,
	[isSearchable] [bit] NOT NULL,
	[isUniqueProduct] [bit] NOT NULL,
	[lastUpdated_updatedAt] [nvarchar](50) NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](20) NOT NULL,
	[mainSupplierId] [nvarchar](20) NOT NULL,
	[productDescription] [nvarchar](50) NOT NULL,
	[productGroup] [nvarchar](20) NOT NULL,
	[productId] [nvarchar](20) NOT NULL,
	[provideSearchInformation] [bit] NOT NULL,
	[purchaseInformation_maxStockLevel] [int] NOT NULL,
	[purchaseInformation_orderPoint] [int] NOT NULL,
	[purchaseInformation_orderQuantity] [int] NOT NULL,
	[purchaseInformation_purchaseRule] [nvarchar](20) NOT NULL,
	[purchaseInformation_taxCode] [nvarchar](20) NOT NULL,
	[purchasePricing_contractControl] [nvarchar](20) NOT NULL,
	[purchasePricing_contractId] [nvarchar](20) NOT NULL,
	[purchasePricing_formulaReference] [nvarchar](20) NOT NULL,
	[purchasePricing_purchasedViaFixedContractOnly] [bit] NOT NULL,
	[purchasePricing_standardCost] [int] NOT NULL,
	[salesPricing_addUp] [int] NOT NULL,
	[salesPricing_priceGroup] [nvarchar](20) NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[stockedQuantity] [int] NOT NULL,
	[unit] [nvarchar](20) NOT NULL,
	[useAmountNotUnits] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_Products] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[articleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
