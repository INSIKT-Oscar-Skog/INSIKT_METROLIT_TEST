SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_unit4_GeneralLedgerTransactions_companyId_lastUpdated_updatedAt] ON [unit4].[GeneralLedgerTransactions]
(
	[companyId] ASC,
	[lastUpdated_updatedAt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
