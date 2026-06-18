SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [app].[HierarchyExtraColumnLog](
	[HierarchyLogID] [int] NOT NULL,
	[HierarchyExtraColumnID] [int] NOT NULL,
	[HierarchyID] [int] NOT NULL,
	[ColumnName] [sysname] NOT NULL,
	[ValueExpression] [nvarchar](1000) NOT NULL,
	[DataType] [varchar](100) NOT NULL,
	[DefaultEmptyValueExpression] [nvarchar](1000) NULL,
 CONSTRAINT [PK_app_HierarchyExtraColumnLog] PRIMARY KEY CLUSTERED 
(
	[HierarchyLogID] ASC,
	[HierarchyExtraColumnID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [IX_app_HierarchyExtraColumn_HierarchyNameLog] UNIQUE NONCLUSTERED 
(
	[HierarchyLogID] ASC,
	[HierarchyID] ASC,
	[ColumnName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
ALTER TABLE [app].[HierarchyExtraColumnLog]  WITH CHECK ADD  CONSTRAINT [FK_app_HierarchyExtraColumn_Hierarchy_Log] FOREIGN KEY([HierarchyLogID], [HierarchyID])
REFERENCES [app].[HierarchyLog] ([HierarchyLogID], [HierarchyID])
GO
ALTER TABLE [app].[HierarchyExtraColumnLog] CHECK CONSTRAINT [FK_app_HierarchyExtraColumn_Hierarchy_Log]
GO
ALTER TABLE [app].[HierarchyExtraColumnLog]  WITH CHECK ADD  CONSTRAINT [FK_dw_HierarchyExtraColumnLog_HierarchyLogInfo] FOREIGN KEY([HierarchyLogID])
REFERENCES [app].[HierarchyLogInfo] ([HierarchyLogID])
GO
ALTER TABLE [app].[HierarchyExtraColumnLog] CHECK CONSTRAINT [FK_dw_HierarchyExtraColumnLog_HierarchyLogInfo]
GO
