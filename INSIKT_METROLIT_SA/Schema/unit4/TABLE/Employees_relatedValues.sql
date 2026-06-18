SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Employees_relatedValues](
	[companyId] [nvarchar](20) NOT NULL,
	[personId] [nvarchar](20) NOT NULL,
	[dateFrom] [datetime] NOT NULL,
	[dateTo] [datetime] NOT NULL,
	[percentage] [decimal](19, 1) NULL,
	[relatedValue] [nvarchar](20) NULL,
	[relationGroup] [nvarchar](20) NULL,
	[relationId] [nvarchar](20) NULL,
	[relationName] [nvarchar](30) NOT NULL,
	[relId] [nvarchar](30) NULL,
	[description] [nvarchar](max) NULL,
	[status] [nvarchar](1) NULL,
	[unitValue] [decimal](19, 1) NULL,
 CONSTRAINT [PK_unit4_Employees_relatedValues] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[personId] ASC,
	[relationName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
