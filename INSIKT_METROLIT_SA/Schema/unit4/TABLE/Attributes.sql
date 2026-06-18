SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Attributes](
	[attributeId] [nvarchar](20) NOT NULL,
	[attributeName] [nvarchar](30) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[dataLength] [int] NOT NULL,
	[dataType] [nvarchar](1) NOT NULL,
	[description] [nvarchar](255) NOT NULL,
	[dimensionPosition] [nvarchar](1) NOT NULL,
	[hasDataControl] [bit] NOT NULL,
	[hasDateRangeOnRelatedValues] [bit] NOT NULL,
	[hasPeriodRangeControl] [bit] NOT NULL,
	[isEnabledForLinkingContactPoints] [bit] NOT NULL,
	[isEnabledForWorkflow] [bit] NOT NULL,
	[isFormMasterFile] [bit] NOT NULL,
	[isMasterFileAttribute] [bit] NOT NULL,
	[isObject] [bit] NOT NULL,
	[ownerAttributeId] [nvarchar](20) NOT NULL,
	[ownerAttributeName] [nvarchar](20) NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[typeOfMaintenance] [nvarchar](1) NOT NULL,
	[typeOfUnit] [nvarchar](20) NOT NULL,
	[updatedAt] [datetime] NOT NULL,
	[updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_Attributes] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[attributeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
