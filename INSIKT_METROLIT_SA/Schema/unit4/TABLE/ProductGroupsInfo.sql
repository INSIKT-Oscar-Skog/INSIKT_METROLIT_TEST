SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[ProductGroupsInfo](
	[bonusAccount] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[consumptionAccount] [nvarchar](20) NOT NULL,
	[costAccount] [nvarchar](20) NOT NULL,
	[defaultPurchasetTaxCode] [nvarchar](20) NOT NULL,
	[defaultSalesTaxCode] [nvarchar](20) NOT NULL,
	[description] [nvarchar](50) NOT NULL,
	[directory] [int] NOT NULL,
	[discountAccount] [nvarchar](20) NOT NULL,
	[finishedGoodsAccount] [nvarchar](20) NOT NULL,
	[formula] [nvarchar](20) NOT NULL,
	[internalCostAccount] [nvarchar](20) NOT NULL,
	[internalIncomeAccount] [nvarchar](20) NOT NULL,
	[internalOrderCostAccount] [nvarchar](20) NOT NULL,
	[internalOrderIncomeAccount] [nvarchar](20) NOT NULL,
	[inventoryAccount] [nvarchar](20) NOT NULL,
	[lastUpdated_updatedAt] [nvarchar](50) NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](20) NOT NULL,
	[preliminarySupplierDebtAccount] [nvarchar](20) NOT NULL,
	[priceGroup] [nvarchar](20) NOT NULL,
	[productGroup] [nvarchar](20) NOT NULL,
	[productionAccount] [nvarchar](20) NOT NULL,
	[purchaseDiscrepancyAccount] [nvarchar](20) NOT NULL,
	[saleAccount] [nvarchar](20) NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[suspenseAccount] [nvarchar](20) NOT NULL,
	[wasteAccount] [nvarchar](20) NOT NULL,
	[workInProgressAccount] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_unit4_ProductGroupsInfo] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[productGroup] ASC,
	[saleAccount] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
