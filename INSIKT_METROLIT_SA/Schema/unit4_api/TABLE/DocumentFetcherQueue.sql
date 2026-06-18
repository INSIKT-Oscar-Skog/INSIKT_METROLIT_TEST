SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4_api].[DocumentFetcherQueue](
	[docGuid] [uniqueidentifier] NOT NULL,
	[CompanyId] [nvarchar](20) NOT NULL,
	[SA_Extract] [bit] NOT NULL,
	[revision] [int] NOT NULL,
 CONSTRAINT [PK_unit4_api_DocumentFetcherQueue] PRIMARY KEY CLUSTERED 
(
	[docGuid] ASC,
	[CompanyId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [unit4_api].[DocumentFetcherQueue] ADD  CONSTRAINT [DF_unit4_api_DocumentFetcherQueue_SA_Extract]  DEFAULT ((1)) FOR [SA_Extract]
GO
