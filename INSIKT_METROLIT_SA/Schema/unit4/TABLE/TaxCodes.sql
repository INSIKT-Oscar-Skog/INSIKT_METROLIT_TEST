SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[TaxCodes](
	[cashPrinciple] [bit] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[currencyCode] [nvarchar](20) NOT NULL,
	[description] [nvarchar](100) NOT NULL,
	[isVatReporting] [bit] NOT NULL,
	[isVatReverseCharge] [bit] NOT NULL,
	[lastUpdated_updatedAt] [nvarchar](50) NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](20) NOT NULL,
	[percentage_dateFrom] [nvarchar](50) NOT NULL,
	[percentage_dateTo] [nvarchar](50) NOT NULL,
	[percentage_factorVat] [int] NOT NULL,
	[percentage_nonRecoverableVatAccount] [nvarchar](20) NOT NULL,
	[percentage_status] [nvarchar](20) NOT NULL,
	[percentage_vatAccount] [nvarchar](20) NOT NULL,
	[percentage_vatPercent] [int] NOT NULL,
	[rounding] [int] NOT NULL,
	[roundingClosest] [bit] NOT NULL,
	[roundingDownwards] [bit] NOT NULL,
	[roundingUpwards] [bit] NOT NULL,
	[taxCode] [nvarchar](20) NOT NULL,
	[type] [nvarchar](20) NOT NULL,
	[updateAmount] [bit] NOT NULL,
	[usedInAccountsPayable] [bit] NOT NULL,
	[usedInAccountsReceivable] [bit] NOT NULL,
	[usedInGeneralLedger] [bit] NOT NULL,
	[useNetBasedCalculation] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_TaxCodes] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[taxCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
