SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_Forecasts_Response](
	[transactionId] [int] NOT NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[version] [nvarchar](100) NOT NULL,
	[dim1] [nvarchar](100) NULL,
	[dim2] [nvarchar](100) NULL,
	[dim3] [nvarchar](100) NULL,
	[dim4] [nvarchar](100) NULL,
	[dim5] [nvarchar](100) NULL,
	[dim6] [nvarchar](100) NULL,
	[dim7] [nvarchar](100) NULL,
	[freeDim1] [nvarchar](100) NULL,
	[freeDim2] [nvarchar](100) NULL,
	[freeDim3] [nvarchar](100) NULL,
	[freeDim4] [nvarchar](100) NULL,
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_unit4_Send_Forecasts_Response] PRIMARY KEY CLUSTERED 
(
	[SA_SendSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
