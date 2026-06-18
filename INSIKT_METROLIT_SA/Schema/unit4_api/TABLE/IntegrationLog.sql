SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4_api].[IntegrationLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Logged] [datetime2](7) NOT NULL,
	[LogLevel] [nvarchar](10) NULL,
	[Message] [nvarchar](max) NULL,
	[Logger] [nvarchar](255) NULL,
	[CallSite] [nvarchar](max) NULL,
	[Exception] [nvarchar](max) NULL,
	[InnerException] [nvarchar](max) NULL,
 CONSTRAINT [PK_unit4_api_IntegrationLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
