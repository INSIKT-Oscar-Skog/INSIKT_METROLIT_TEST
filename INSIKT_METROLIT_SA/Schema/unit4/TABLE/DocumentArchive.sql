SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[DocumentArchive](
	[checkoutUser] [nvarchar](max) NULL,
	[description] [nvarchar](100) NULL,
	[docGuid] [uniqueidentifier] NOT NULL,
	[documentType] [nvarchar](20) NOT NULL,
	[expiryDate] [datetime] NOT NULL,
	[filename] [nvarchar](100) NOT NULL,
	[fileSize] [int] NOT NULL,
	[freeText] [nvarchar](250) NULL,
	[index1] [nvarchar](50) NULL,
	[index10] [nvarchar](max) NULL,
	[index2] [nvarchar](50) NULL,
	[index3] [nvarchar](50) NULL,
	[index4] [nvarchar](50) NULL,
	[index5] [nvarchar](50) NULL,
	[index6] [nvarchar](50) NULL,
	[index7] [nvarchar](50) NULL,
	[index8] [nvarchar](50) NULL,
	[index9] [nvarchar](50) NULL,
	[indexId1] [nvarchar](20) NULL,
	[indexId10] [nvarchar](20) NULL,
	[indexId2] [nvarchar](20) NULL,
	[indexId3] [nvarchar](20) NULL,
	[indexId4] [nvarchar](20) NULL,
	[indexId5] [nvarchar](20) NULL,
	[indexId6] [nvarchar](20) NULL,
	[indexId7] [nvarchar](20) NULL,
	[indexId8] [nvarchar](20) NULL,
	[indexId9] [nvarchar](20) NULL,
	[library] [nvarchar](20) NULL,
	[mimeType] [nvarchar](100) NULL,
	[revision] [int] NOT NULL,
	[status] [nvarchar](10) NULL,
	[statusCheck] [nvarchar](10) NULL,
	[updatedAt] [datetime] NULL,
	[updatedBy] [nvarchar](20) NULL,
 CONSTRAINT [PK_unit4_DocumentArchive] PRIMARY KEY CLUSTERED 
(
	[docGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
