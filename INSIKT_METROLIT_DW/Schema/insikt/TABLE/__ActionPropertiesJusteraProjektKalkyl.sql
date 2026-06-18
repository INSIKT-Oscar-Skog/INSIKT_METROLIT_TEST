SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[__ActionPropertiesJusteraProjektKalkyl](
	[FCObjectPropertyID] [int] NULL,
	[ValueNumeric] [float] NULL,
	[ValueString] [nvarchar](max) NULL,
	[FCObjectPropertyPredefinedValueID] [int] NULL,
	[OldValueNumeric] [float] NULL,
	[OldValueString] [nvarchar](max) NULL,
	[OldFCObjectPropertyPredefinedValueID] [int] NULL,
	[HasChanged] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
