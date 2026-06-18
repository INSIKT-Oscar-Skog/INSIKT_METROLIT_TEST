SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[RoleTaskRelation_backup1222](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[RoleID] [int] NOT NULL,
	[TaskID] [int] NOT NULL,
	[FCTypeID] [int] NULL,
	[FCObjectTypeID] [int] NULL,
	[FCProjectCalcStepTypeID] [int] NULL,
	[PluginName] [varchar](255) NULL,
	[FCRoleID] [int] NULL,
	[InheritanceTypeID] [int] NULL,
	[FileUploadTypeID] [int] NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
