SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4_api].[Company](
	[CompanyID] [nvarchar](20) NOT NULL,
	[Name] [nvarchar](512) NOT NULL,
	[ExtractData] [bit] NOT NULL,
	[FromPeriod] [int] NULL,
 CONSTRAINT [PK_unit4_api_Company] PRIMARY KEY CLUSTERED 
(
	[CompanyID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [unit4_api].[Company] ADD  CONSTRAINT [DF_unit4_api_Company_ExtractData]  DEFAULT ((1)) FOR [ExtractData]
GO
ALTER TABLE [unit4_api].[Company] ADD  CONSTRAINT [DF_unit4_api_Company_FromPeriod]  DEFAULT (format(dateadd(year,(-5),getdate()),'yyyyMM')) FOR [FromPeriod]
GO
