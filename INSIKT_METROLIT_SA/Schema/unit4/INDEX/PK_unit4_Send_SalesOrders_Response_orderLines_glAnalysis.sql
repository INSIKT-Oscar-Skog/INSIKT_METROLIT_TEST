ALTER TABLE [unit4].[Send_SalesOrders_Response_orderLines_glAnalysis] ADD  CONSTRAINT [PK_unit4_Send_SalesOrders_Response_orderLines_glAnalysis] PRIMARY KEY CLUSTERED 
(
	[SA_BatchID] ASC,
	[orderLineNumber] ASC,
	[lineNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
