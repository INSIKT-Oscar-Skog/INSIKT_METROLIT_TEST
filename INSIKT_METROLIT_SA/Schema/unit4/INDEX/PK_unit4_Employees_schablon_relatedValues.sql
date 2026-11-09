SET ANSI_PADDING ON

GO
ALTER TABLE [unit4].[Employees_schablon_relatedValues] ADD  CONSTRAINT [PK_unit4_Employees_schablon_relatedValues] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[personId] ASC,
	[relatedValue_array_index] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
