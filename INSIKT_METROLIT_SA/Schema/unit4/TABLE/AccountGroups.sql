SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[AccountGroups](
	[accountClass] [nvarchar](5) NOT NULL,
	[accountGroup] [nvarchar](20) NOT NULL,
	[accountLevel] [nvarchar](1) NOT NULL,
	[accountMultiplier] [decimal](28, 8) NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[description] [nvarchar](1024) NOT NULL,
	[lastUpdated_updatedAt] [datetime] NOT NULL,
	[lastUpdated_updatedBy] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_unit4_AccountGroups] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[accountGroup] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
