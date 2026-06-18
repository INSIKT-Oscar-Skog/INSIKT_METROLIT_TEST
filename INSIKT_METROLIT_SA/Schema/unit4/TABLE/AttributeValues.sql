SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[AttributeValues](
	[attributeId] [nvarchar](20) NOT NULL,
	[attributeName] [nvarchar](20) NOT NULL,
	[attributeValue] [nvarchar](50) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[customValue] [decimal](19, 1) NOT NULL,
	[description] [nvarchar](250) NOT NULL,
	[owner] [nvarchar](20) NOT NULL,
	[ownerAttributeId] [nvarchar](20) NOT NULL,
	[ownerAttributeName] [nvarchar](20) NOT NULL,
	[periodFrom] [int] NOT NULL,
	[periodTo] [int] NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_AttributeValues] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[attributeId] ASC,
	[attributeValue] ASC,
	[periodFrom] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
