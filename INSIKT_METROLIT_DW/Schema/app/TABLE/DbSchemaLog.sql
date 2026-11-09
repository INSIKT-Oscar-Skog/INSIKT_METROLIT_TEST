SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [app].[DbSchemaLog](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[DateTime] [datetime] NOT NULL,
	[EventType] [nvarchar](128) NULL,
	[SchemaName] [nvarchar](128) NULL,
	[ObjectType] [nvarchar](128) NULL,
	[ObjectName] [nvarchar](128) NULL,
	[TargetObjectName] [nvarchar](128) NULL,
	[TargetObjectType] [nvarchar](128) NULL,
	[TargetObjectDefinition] [nvarchar](max) NULL,
	[DbSchemaLogBatchID] [int] NULL,
	[EventData] [xml] NULL,
	[SessionId] [int] NULL,
	[LoginName] [nvarchar](128) NOT NULL,
 CONSTRAINT [PK_DbSchemaLog] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_app_DbSchemaLog_Login] ON [app].[DbSchemaLog]
(
	[LoginName] ASC,
	[Id] ASC
)
INCLUDE ( 	[SessionId]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_app_DbSchemaLog_TargetObjectName_SchemaName_TargetObjectType] ON [app].[DbSchemaLog]
(
	[TargetObjectName] ASC,
	[SchemaName] ASC,
	[TargetObjectType] ASC,
	[Id] ASC
)
INCLUDE ( 	[TargetObjectDefinition]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_DbSchemaLog_SessionId] ON [app].[DbSchemaLog]
(
	[SessionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [app].[DbSchemaLog] ADD  CONSTRAINT [DF_DatabaseLogs_DateTime]  DEFAULT (getutcdate()) FOR [DateTime]
GO
