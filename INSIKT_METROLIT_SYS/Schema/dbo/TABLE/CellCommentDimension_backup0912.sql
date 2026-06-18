SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CellCommentDimension_backup0912](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[CellCommentID] [int] NOT NULL,
	[DimensionName] [nvarchar](50) NOT NULL,
	[HierarchyName] [nvarchar](50) NULL,
	[FullMemberName] [nvarchar](300) NOT NULL,
	[ElementKey] [nvarchar](100) NULL,
	[CellCommentTypeID] [int] NULL
) ON [PRIMARY]

GO
