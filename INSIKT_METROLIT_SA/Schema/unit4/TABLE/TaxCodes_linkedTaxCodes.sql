SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[TaxCodes_linkedTaxCodes](
	[companyId] [nvarchar](20) NOT NULL,
	[taxCode] [nvarchar](20) NOT NULL,
	[linkedTaxCode] [nvarchar](20) NOT NULL,
	[taxSystem] [nvarchar](20) NOT NULL,
	[useBaseInclusiveVat] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_TaxCodes_linkedTaxCodes] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[taxCode] ASC,
	[linkedTaxCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
