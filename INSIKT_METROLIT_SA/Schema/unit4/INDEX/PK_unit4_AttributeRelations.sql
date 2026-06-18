SET ANSI_PADDING ON

GO
ALTER TABLE [unit4].[AttributeRelations] ADD  CONSTRAINT [PK_unit4_AttributeRelations] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[attributeId] ASC,
	[attributeValueFrom] ASC,
	[attributeValueTo] ASC,
	[relatedAttributeId] ASC,
	[relationValue] ASC,
	[relationDateFrom] ASC,
	[relationValueStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
