CREATE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier_FCObjectID] ON [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
