SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [app].[DimensionPartType_20260312](
	[DimensionPartTypeID] [int] NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](512) NULL,
	[IDColumnName] [nvarchar](100) NULL,
	[AddNullMembers] [bit] NOT NULL,
	[TableName] [nvarchar](263) NULL
) ON [PRIMARY]

GO
