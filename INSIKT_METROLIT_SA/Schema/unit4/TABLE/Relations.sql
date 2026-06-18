SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Relations](
	[attributeId] [nvarchar](20) NOT NULL,
	[attributeName] [nvarchar](20) NOT NULL,
	[canHaveDuplicate] [bit] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[enableDate] [bit] NOT NULL,
	[enabledFixedPd] [bit] NOT NULL,
	[enabledGlAnalysis] [bit] NOT NULL,
	[enabledRate] [bit] NOT NULL,
	[enabledReporting] [bit] NOT NULL,
	[enabledResource] [bit] NOT NULL,
	[fixedFixedPd] [bit] NOT NULL,
	[fixedGlAnalysis] [bit] NOT NULL,
	[fixedRate] [bit] NOT NULL,
	[fixedReporting] [bit] NOT NULL,
	[flag] [nvarchar](1) NOT NULL,
	[locked] [bit] NOT NULL,
	[module] [nvarchar](max) NOT NULL,
	[noDateCheck] [bit] NOT NULL,
	[percentwiseDistributionAllowed] [bit] NOT NULL,
	[periodType] [nvarchar](20) NOT NULL,
	[position] [bit] NOT NULL,
	[relatedAttributeId] [nvarchar](20) NOT NULL,
	[relatedAttributeName] [nvarchar](50) NOT NULL,
	[relationGroup] [nvarchar](20) NOT NULL,
	[required] [nvarchar](1) NOT NULL,
	[sortOrder] [int] NOT NULL,
	[typeOfMaintenance] [nvarchar](1) NOT NULL,
	[typeOfUnit] [nvarchar](20) NOT NULL,
	[updatedAt] [datetime] NOT NULL,
	[updatedBy] [nvarchar](50) NOT NULL,
	[visibleOfficeHs] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_Relations] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[attributeId] ASC,
	[relatedAttributeId] ASC,
	[sortOrder] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
