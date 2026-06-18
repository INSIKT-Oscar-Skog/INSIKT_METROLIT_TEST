SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Projects](
	[category1] [nvarchar](max) NOT NULL,
	[category2] [nvarchar](max) NOT NULL,
	[category3] [nvarchar](20) NOT NULL,
	[category4] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[containsWorkOrders] [bit] NOT NULL,
	[costCentre] [nvarchar](5) NOT NULL,
	[isGlobalProject] [bit] NOT NULL,
	[isSupportingProject] [bit] NOT NULL,
	[mainProject] [nvarchar](20) NOT NULL,
	[projectId] [nvarchar](30) NOT NULL,
	[projectManagerId] [nvarchar](50) NOT NULL,
	[projectName] [nvarchar](255) NOT NULL,
	[projectType] [nvarchar](3) NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[customerInformation_currencyType] [nvarchar](1) NOT NULL,
	[customerInformation_customerId] [nvarchar](20) NOT NULL,
	[customerInformation_externalReference] [nvarchar](max) NOT NULL,
	[customerInformation_invoiceSeparately] [bit] NOT NULL,
	[customerInformation_invoiceStatus] [nvarchar](1) NOT NULL,
	[customerInformation_reference] [nvarchar](128) NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
	[customFieldGroups_attestlev_beloppsnivaa_1_fx] [nvarchar](20) NULL,
	[customFieldGroups_attestlev_beloppsnivaa_2_fx] [nvarchar](20) NULL,
	[customFieldGroups_attestlev_beloppsnivaa_3_fx] [nvarchar](20) NULL,
	[customFieldGroups_attestlev_beloppsnivaa_4_fx] [nvarchar](20) NULL,
	[customFieldGroups_attestlev_beloppsnivaa_5_fx] [nvarchar](20) NULL,
 CONSTRAINT [PK_unit4_Projects] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[projectId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
