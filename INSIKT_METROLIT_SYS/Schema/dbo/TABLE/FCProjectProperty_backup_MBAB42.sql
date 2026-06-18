SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[FCProjectProperty_backup_MBAB42](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](255) NOT NULL,
	[Datatype] [varchar](50) NOT NULL,
	[ReadOnly] [bit] NOT NULL,
	[QueryToSetReadOnly] [nvarchar](max) NULL,
	[ControlID] [int] NOT NULL,
	[Visible] [bit] NOT NULL,
	[isProjectID] [bit] NOT NULL,
	[isProjectName] [bit] NOT NULL,
	[isProjectCode] [bit] NOT NULL,
	[SortOrder] [int] NULL,
	[QueryToFillPredefinedValues] [nvarchar](max) NULL,
	[isUser] [bit] NOT NULL,
	[isMandatory] [bit] NOT NULL,
	[isMultiselect] [bit] NOT NULL,
	[isTotalSumForValue] [bit] NOT NULL,
	[FCTypeID] [int] NOT NULL,
	[CompanyID] [int] NOT NULL,
	[Indent] [int] NOT NULL,
	[QueryToComputeValue] [nvarchar](max) NULL,
	[Description] [nvarchar](max) NULL,
	[DisableIsUserPreselection] [bit] NOT NULL,
	[isParentProject] [bit] NOT NULL,
	[DisablePredefinedValueCache] [bit] NOT NULL,
	[IsSearchable] [bit] NOT NULL,
	[ConfirmText] [nvarchar](max) NULL,
	[IsDeleted] [bit] NOT NULL,
	[DisplayName] [nvarchar](255) NULL,
	[Placeholder] [nvarchar](255) NULL,
	[RoleID] [int] NULL,
	[FormatString] [nvarchar](50) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
