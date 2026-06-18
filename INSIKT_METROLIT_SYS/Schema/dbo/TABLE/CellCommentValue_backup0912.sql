SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CellCommentValue_backup0912](
	[CellCommentID] [int] NOT NULL,
	[MultipleChoiceID] [int] NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[BitValue] [bit] NULL,
	[DateValue] [datetime] NULL,
	[TextValue] [nvarchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
