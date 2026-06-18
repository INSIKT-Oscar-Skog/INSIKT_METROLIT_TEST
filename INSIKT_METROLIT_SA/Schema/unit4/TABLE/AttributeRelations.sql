SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[AttributeRelations](
	[attributeId] [nvarchar](20) NOT NULL,
	[attributeName] [nvarchar](20) NOT NULL,
	[attributeValue] [nvarchar](20) NOT NULL,
	[attributeValueFrom] [nvarchar](20) NOT NULL,
	[attributeValueTo] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[relatedAttributeId] [nvarchar](20) NOT NULL,
	[relatedAttributeName] [nvarchar](100) NOT NULL,
	[relationDateFrom] [datetime] NOT NULL,
	[relationDateTo] [datetime] NOT NULL,
	[relationValue] [nvarchar](50) NOT NULL,
	[relationValueStatus] [nvarchar](1) NOT NULL,
 CONSTRAINT [PK_unit4_AttributeRelations] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[attributeId] ASC,
	[attributeValueFrom] ASC,
	[attributeValueTo] ASC,
	[relatedAttributeId] ASC,
	[relationValue] ASC,
	[relationDateFrom] ASC,
	[relationValueStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [unit4].[AttributeRelations] ADD  CONSTRAINT [DF_unit4_AttributeRelations_relationValueStatus]  DEFAULT ('') FOR [relationValueStatus]
GO
