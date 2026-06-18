SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[WorkOrders](
	[category1] [nvarchar](max) NOT NULL,
	[category2] [nvarchar](max) NOT NULL,
	[category3] [nvarchar](20) NOT NULL,
	[category4] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[costCentre] [nvarchar](5) NOT NULL,
	[dateFrom] [datetime] NOT NULL,
	[dateTo] [datetime] NOT NULL,
	[projectId] [nvarchar](20) NOT NULL,
	[projectManagerId] [nvarchar](20) NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[workOrderId] [nvarchar](20) NOT NULL,
	[workOrderName] [nvarchar](255) NOT NULL,
	[customerInformation_customerId] [nvarchar](20) NOT NULL,
	[customerInformation_externalReference] [nvarchar](50) NOT NULL,
	[customerInformation_invoiceSeparately] [bit] NOT NULL,
	[customerInformation_invoiceStatus] [nvarchar](1) NOT NULL,
	[customerInformation_reference] [nvarchar](30) NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_WorkOrders] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[workOrderId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
