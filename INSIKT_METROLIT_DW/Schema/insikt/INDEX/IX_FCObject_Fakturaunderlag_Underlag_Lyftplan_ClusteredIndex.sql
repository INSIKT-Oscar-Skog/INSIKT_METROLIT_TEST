CREATE CLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Lyftplan_ClusteredIndex] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Lyftplan]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
