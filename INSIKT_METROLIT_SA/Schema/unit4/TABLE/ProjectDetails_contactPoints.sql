SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[ProjectDetails_contactPoints](
	[companyId] [nvarchar](20) NOT NULL,
	[projectId] [nvarchar](20) NOT NULL,
	[contactPointType] [nvarchar](20) NOT NULL,
	[address_countryCode] [nvarchar](20) NULL,
	[address_place] [nvarchar](50) NULL,
	[address_postcode] [nvarchar](20) NULL,
	[address_province] [nvarchar](100) NULL,
	[address_streetAddress] [nvarchar](100) NULL,
 CONSTRAINT [PK_unit4_ProjectDetails_contactPoints] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[projectId] ASC,
	[contactPointType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
