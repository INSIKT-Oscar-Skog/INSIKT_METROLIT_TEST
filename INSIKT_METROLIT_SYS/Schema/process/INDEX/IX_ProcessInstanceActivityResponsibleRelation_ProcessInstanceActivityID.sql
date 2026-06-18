CREATE UNIQUE CLUSTERED INDEX [IX_ProcessInstanceActivityResponsibleRelation_ProcessInstanceActivityID] ON [process].[ProcessInstanceActivityResponsibleRelation]
(
	[ProcessInstanceActivityID] ASC,
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
