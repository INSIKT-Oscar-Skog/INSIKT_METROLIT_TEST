CREATE NONCLUSTERED INDEX [IX_Scorecard_UserRecentSelection] ON [scorecard].[UserRecentSelection]
(
	[UserID] ASC,
	[RunningAsUserID] ASC,
	[ModelTypeID] ASC,
	[OrganisationMemberID] ASC,
	[OpenedDate] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
