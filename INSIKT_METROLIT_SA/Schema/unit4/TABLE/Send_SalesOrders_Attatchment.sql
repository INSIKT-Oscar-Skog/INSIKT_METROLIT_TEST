SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_Attatchment](
	[companyId] [nvarchar](20) NOT NULL,
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
	[fileName] [nvarchar](512) NOT NULL,
	[SA_SendStatusID] [int] NOT NULL,
	[orderNumber] [nvarchar](20) NOT NULL,
	[fileContent] [varbinary](max) NULL,
	[docType] [nvarchar](20) NOT NULL,
	[indexes_JSON] [nvarchar](max) NOT NULL,
	[title] [nvarchar](max) NOT NULL,
	[mimeType] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_Attatchment] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[fileName] ASC,
	[SA_SendSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
