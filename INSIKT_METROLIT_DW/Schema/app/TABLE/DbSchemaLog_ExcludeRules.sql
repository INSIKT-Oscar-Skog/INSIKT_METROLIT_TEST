SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [app].[DbSchemaLog_ExcludeRules](
	[ExcludeRuleID] [int] IDENTITY(1,1) NOT NULL,
	[TargetObjectName] [nvarchar](128) NOT NULL,
	[SchemaName] [nvarchar](128) NOT NULL,
	[TargetObjectType] [nvarchar](128) NOT NULL,
	[ExcludeTypeID] [int] NOT NULL,
	[Description] [nvarchar](2048) NULL,
 CONSTRAINT [PK_DbSchemaLog_ExcludeRules] PRIMARY KEY CLUSTERED 
(
	[ExcludeRuleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [app].[DbSchemaLog_ExcludeRules] ADD  CONSTRAINT [DF_DbSchemaLog_ExcludeRules_TargetObjectName]  DEFAULT ('%') FOR [TargetObjectName]
GO
ALTER TABLE [app].[DbSchemaLog_ExcludeRules] ADD  CONSTRAINT [DF_DbSchemaLog_ExcludeRules_SchemaName]  DEFAULT ('%') FOR [SchemaName]
GO
ALTER TABLE [app].[DbSchemaLog_ExcludeRules] ADD  CONSTRAINT [DF_DbSchemaLog_ExcludeRules_TargetObjectType]  DEFAULT ('%') FOR [TargetObjectType]
GO
ALTER TABLE [app].[DbSchemaLog_ExcludeRules] ADD  CONSTRAINT [DF_DbSchemaLog_ExcludeRules_ExcludeTypeID]  DEFAULT ((1)) FOR [ExcludeTypeID]
GO
