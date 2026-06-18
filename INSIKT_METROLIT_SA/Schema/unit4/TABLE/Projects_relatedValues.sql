SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Projects_relatedValues](
	[companyId] [nvarchar](20) NOT NULL,
	[projectId] [nvarchar](20) NOT NULL,
	[dateFrom] [datetime] NOT NULL,
	[dateTo] [datetime] NOT NULL,
	[percentage] [decimal](19, 1) NOT NULL,
	[relatedValue] [nvarchar](20) NOT NULL,
	[relationGroup] [nvarchar](20) NOT NULL,
	[relationId] [nvarchar](20) NOT NULL,
	[relationName] [nvarchar](30) NOT NULL,
	[unitValue] [decimal](19, 1) NOT NULL,
 CONSTRAINT [PK_unit4_Projects_relatedValues] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[projectId] ASC,
	[relationId] ASC,
	[dateFrom] ASC,
	[relatedValue] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
