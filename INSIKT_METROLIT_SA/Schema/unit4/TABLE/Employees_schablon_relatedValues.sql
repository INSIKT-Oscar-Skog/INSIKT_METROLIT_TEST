SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Employees_schablon_relatedValues](
	[companyId] [nvarchar](8) NOT NULL,
	[personId] [nvarchar](20) NOT NULL,
	[relatedValue_array_index] [int] NOT NULL,
	[dateFrom] [datetime] NOT NULL,
	[dateTo] [datetime] NOT NULL,
	[description] [nvarchar](50) NOT NULL,
	[percentage] [int] NOT NULL,
	[relId] [uniqueidentifier] NOT NULL,
	[relatedValue] [nvarchar](3) NOT NULL,
	[relationGroup] [nvarchar](max) NOT NULL,
	[relationId] [nvarchar](4) NOT NULL,
	[relationName] [nvarchar](12) NOT NULL,
	[status] [nvarchar](1) NOT NULL,
 CONSTRAINT [PK_unit4_Employees_schablon_relatedValues] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[personId] ASC,
	[relatedValue_array_index] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
