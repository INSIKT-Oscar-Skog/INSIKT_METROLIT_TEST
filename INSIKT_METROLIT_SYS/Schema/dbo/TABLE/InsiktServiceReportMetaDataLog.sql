SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InsiktServiceReportMetaDataLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[ReportedPeriod] [int] NULL,
	[ReportedDate] [datetime] NOT NULL,
	[ReportFailed] [bit] NOT NULL,
	[AIDataFullyReported] [bit] NOT NULL,
 CONSTRAINT [PK_InsiktServiceReportMetaDataLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dbo].[InsiktServiceReportMetaDataLog] ADD  CONSTRAINT [DF_InsiktServiceReportMetaDataLog_ReportFailed]  DEFAULT ((0)) FOR [ReportFailed]
GO
ALTER TABLE [dbo].[InsiktServiceReportMetaDataLog] ADD  CONSTRAINT [DF_InsiktServiceReportMetaDataLog_AIDataFullyReported]  DEFAULT ((0)) FOR [AIDataFullyReported]
GO
