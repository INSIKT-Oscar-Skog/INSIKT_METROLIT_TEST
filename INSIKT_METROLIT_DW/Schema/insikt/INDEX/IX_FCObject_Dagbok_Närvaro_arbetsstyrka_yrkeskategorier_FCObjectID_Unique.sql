CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier_FCObjectID_Unique] ON [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
