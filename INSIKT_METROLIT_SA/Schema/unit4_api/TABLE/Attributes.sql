SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4_api].[Attributes](
	[AttributeID] [nvarchar](20) NOT NULL,
	[AttributeName] [nvarchar](512) NOT NULL,
	[ExtractData] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_api_Attributes] PRIMARY KEY CLUSTERED 
(
	[AttributeID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [unit4_api].[Attributes] ADD  CONSTRAINT [DF_unit4_api_Attributes_ExtractData]  DEFAULT ((1)) FOR [ExtractData]
GO
