SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Accounts](
	[account] [nvarchar](10) NOT NULL,
	[accountGroup] [nvarchar](10) NOT NULL,
	[accountName] [nvarchar](200) NOT NULL,
	[accountRule] [int] NOT NULL,
	[accountRuleName] [nvarchar](100) NULL,
	[accountType] [nvarchar](2) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[headOfficeAccount] [nvarchar](max) NOT NULL,
	[periodFrom] [int] NOT NULL,
	[periodTo] [int] NOT NULL,
	[status] [nvarchar](1) NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_unit4_Accounts] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[account] ASC,
	[periodFrom] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
