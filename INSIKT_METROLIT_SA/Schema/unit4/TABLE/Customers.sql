SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Customers](
	[aliasName] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[companyRegistrationNumber] [nvarchar](20) NOT NULL,
	[countryCode] [nvarchar](2) NOT NULL,
	[customerGroupId] [nvarchar](2) NOT NULL,
	[customerId] [nvarchar](20) NOT NULL,
	[customerName] [nvarchar](100) NOT NULL,
	[externalReference] [nvarchar](50) NOT NULL,
	[note] [nvarchar](max) NOT NULL,
	[vatRegistrationNumber] [nvarchar](20) NOT NULL,
	[workflowState] [nvarchar](max) NOT NULL,
	[invoice_calculatePayDiscountOnTax] [bit] NULL,
	[invoice_checkCreditOnHeadOffice] [bit] NULL,
	[invoice_creditLimit] [decimal](9, 1) NULL,
	[invoice_currencyCode] [nvarchar](3) NULL,
	[invoice_discountCode] [nvarchar](max) NULL,
	[invoice_hasFixedCurrency] [bit] NULL,
	[invoice_hasFixedPaymentTerms] [bit] NULL,
	[invoice_hasFixedTaxSystem] [bit] NULL,
	[invoice_headOffice] [nvarchar](20) NULL,
	[invoice_isSundryCustomer] [bit] NULL,
	[invoice_languageCode] [nvarchar](2) NULL,
	[invoice_maxCreditDays] [int] NULL,
	[invoice_message] [nvarchar](max) NULL,
	[invoice_paymentPlanTemplateCode] [nvarchar](max) NULL,
	[invoice_paymentTermsId] [nvarchar](2) NULL,
	[invoice_supplierId] [nvarchar](max) NULL,
	[invoice_taxSystem] [nvarchar](max) NULL,
	[payment_bankAccount] [nvarchar](15) NULL,
	[payment_bankClearingCode] [nvarchar](max) NULL,
	[payment_debtCollectionCode] [nvarchar](1) NULL,
	[payment_expiryDate] [datetime] NULL,
	[payment_iban] [nvarchar](max) NULL,
	[payment_otherAccount] [nvarchar](max) NULL,
	[payment_paymentMethod] [nvarchar](2) NULL,
	[payment_payRecipient] [nvarchar](max) NULL,
	[payment_postalAccount] [nvarchar](7) NULL,
	[payment_status] [nvarchar](1) NULL,
	[payment_swift] [nvarchar](max) NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_Customers] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[customerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
