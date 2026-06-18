SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Projects_activities](
	[companyId] [nvarchar](20) NOT NULL,
	[projectId] [nvarchar](20) NOT NULL,
	[ace] [nvarchar](20) NOT NULL,
	[activityDateFrom] [datetime] NOT NULL,
	[activityDateTo] [datetime] NOT NULL,
	[activityId] [nvarchar](20) NOT NULL,
	[activityInvoiceCode] [nvarchar](20) NOT NULL,
	[activityInvoiceSeparately] [int] NOT NULL,
	[activityName] [nvarchar](100) NOT NULL,
	[activityStatus] [nvarchar](20) NOT NULL,
	[activityUpdatedAt] [datetime] NOT NULL,
	[activityUpdatedBy] [nvarchar](50) NOT NULL,
	[activityWbs] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_unit4_Projects_activities] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[projectId] ASC,
	[activityId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
