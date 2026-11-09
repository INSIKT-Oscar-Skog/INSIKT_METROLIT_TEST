SET ANSI_PADDING ON

GO
ALTER TABLE [unit4].[ProjektreskontraBetald] ADD  CONSTRAINT [PK_unit4_ProjektreskontraBetald] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[invoice_customerId] ASC,
	[invoice_invoiceNumber] ASC,
	[projectId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
