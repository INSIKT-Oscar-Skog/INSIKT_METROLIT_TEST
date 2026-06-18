SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FormattingRuleIcon](
	[Name] [nvarchar](50) NOT NULL,
	[Color] [nchar](7) NULL,
	[Width] [int] NULL,
	[Height] [int] NULL,
	[AnchorX] [int] NULL,
	[AnchorY] [int] NULL,
	[SortOrder] [int] NOT NULL,
 CONSTRAINT [PK_FormattingRuleIcon_1] PRIMARY KEY CLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dbo].[FormattingRuleIcon] ADD  CONSTRAINT [DF_FormattingRuleIcon_SortOrder]  DEFAULT ((999)) FOR [SortOrder]
GO
