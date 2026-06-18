CREATE CLUSTERED INDEX [IX_ScorecardActionLog_ModelTypeVersionOrgEventDate] ON [scorecard].[ActionLog]
(
	[ModelTypeID] ASC,
	[VersionID] ASC,
	[OrganisationMemberID] ASC,
	[EventDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
