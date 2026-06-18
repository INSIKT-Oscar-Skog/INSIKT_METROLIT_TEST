SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_CellCommentDimension_CommentIDWithKeyAndName] ON [dbo].[CellCommentDimension]
(
	[CellCommentID] ASC,
	[DimensionName] ASC,
	[ElementKey] ASC
)
INCLUDE ( 	[ID],
	[FullMemberName],
	[HierarchyName]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
