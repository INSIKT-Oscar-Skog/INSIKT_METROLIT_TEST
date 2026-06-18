SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [custom].[XXX_projectPropertyValues](
	[FCProjectPropertyID] [int] NULL,
	[FCProjectPropertyGroupInstanceID] [int] NULL,
	[IsCurrentGroupInstance] [bit] NULL,
	[ValueNumeric] [float] NULL,
	[ValueString] [nvarchar](max) NULL,
	[FCProjectPropertyPredefinedValueID] [int] NULL,
	[OldValueNumeric] [float] NULL,
	[OldValueString] [nvarchar](max) NULL,
	[OldFCProjectPropertyPredefinedValueID] [int] NULL,
	[HasChanged] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
