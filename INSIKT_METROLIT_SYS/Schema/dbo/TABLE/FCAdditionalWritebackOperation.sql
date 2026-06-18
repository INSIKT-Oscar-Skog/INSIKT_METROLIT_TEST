SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FCAdditionalWritebackOperation](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[MDXFormula] [nvarchar](2000) NOT NULL,
	[FCTypeID] [int] NOT NULL,
	[CompanyID] [int] NOT NULL,
	[PerformActionPerPeriodDistributedTo] [bit] NOT NULL,
	[SortOrder] [int] NULL,
 CONSTRAINT [PK_FCAdditionalWritebackOperation] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
