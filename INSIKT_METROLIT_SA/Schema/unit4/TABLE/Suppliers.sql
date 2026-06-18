SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Suppliers](
	[aliasName] [nvarchar](50) NOT NULL,
	[bankAccount] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](10) NOT NULL,
	[companyRegistrationNumber] [nvarchar](30) NOT NULL,
	[countryCode] [nvarchar](2) NOT NULL,
	[customerId] [nvarchar](max) NOT NULL,
	[expiryDate] [datetime] NOT NULL,
	[externalReference] [nvarchar](50) NOT NULL,
	[headOffice] [nvarchar](20) NOT NULL,
	[languageCode] [nvarchar](2) NOT NULL,
	[note] [nvarchar](max) NOT NULL,
	[priority] [int] NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[supplierGroupId] [nvarchar](2) NOT NULL,
	[supplierId] [nvarchar](20) NOT NULL,
	[supplierName] [nvarchar](100) NOT NULL,
	[swift] [nvarchar](max) NOT NULL,
	[vatRegistrationNumber] [nvarchar](30) NOT NULL,
	[workflowState] [nvarchar](max) NOT NULL,
	[invoice_calculatePayDiscountOnTax] [bit] NULL,
	[invoice_creditLimit] [decimal](9, 1) NULL,
	[invoice_currencyCode] [nvarchar](3) NULL,
	[invoice_discountCode] [nvarchar](max) NULL,
	[invoice_hasFixedCurrency] [bit] NULL,
	[invoice_hasFixedPaymentTerms] [bit] NULL,
	[invoice_hasFixedPaymethod] [bit] NULL,
	[invoice_hasFixedTaxCode] [bit] NULL,
	[invoice_hasFixedTaxSystem] [bit] NULL,
	[invoice_message] [nvarchar](max) NULL,
	[invoice_paymentMethod] [nvarchar](2) NULL,
	[invoice_paymentTermsId] [nvarchar](20) NULL,
	[invoice_taxCode] [nvarchar](20) NULL,
	[invoice_taxFilingRequirement] [nvarchar](1) NULL,
	[invoice_taxSystem] [nvarchar](max) NULL,
	[payment_bankClearingCode] [nvarchar](max) NULL,
	[payment_cashDelay] [int] NULL,
	[payment_hasFixedPaymentRecipient] [bit] NULL,
	[payment_iban] [nvarchar](max) NULL,
	[payment_otherAccount] [nvarchar](50) NULL,
	[payment_paymentDelay] [int] NULL,
	[payment_payRecipient] [nvarchar](20) NULL,
	[payment_postalAccount] [nvarchar](20) NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_Suppliers] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[supplierId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
