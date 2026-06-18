SET ANSI_PADDING ON

GO
ALTER TABLE [unit4].[GeneralLedgerTransactions] ADD  CONSTRAINT [PK_unit4_GeneralLedgerTransactions] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[transactionNumber] ASC,
	[additionalInformation_sequenceNumber] ASC,
	[lastUpdated_updatedAt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
