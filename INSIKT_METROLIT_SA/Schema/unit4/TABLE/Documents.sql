SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [unit4].[Documents](
	[checkoutUserId] [nvarchar](20) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[description] [nvarchar](150) NOT NULL,
	[docSize] [int] NOT NULL,
	[docType] [nvarchar](20) NOT NULL,
	[fileContent] [varbinary](max) NOT NULL,
	[fileName] [nvarchar](150) NOT NULL,
	[id] [uniqueidentifier] NOT NULL,
	[lastUpdate_updatedAt] [datetime] NOT NULL,
	[lastUpdate_updatedBy] [nvarchar](100) NOT NULL,
	[mimeType] [nvarchar](20) NOT NULL,
	[revisionNo] [int] NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[title] [nvarchar](150) NOT NULL,
 CONSTRAINT [PK_unit4_Documents] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
