SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_CellCommentDimension_CellCommentTypeID] ON [dbo].[CellCommentDimension]
(
	[CellCommentTypeID] ASC
)
INCLUDE ( 	[CellCommentID],
	[DimensionName],
	[HierarchyName],
	[FullMemberName]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
