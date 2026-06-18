SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Nr] [int] NULL,
	[Property_Yrkeskategori] [nvarchar](1000) NULL,
 CONSTRAINT [PK_FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier_FCObjectID] ON [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier_FCObjectID_Unique] ON [insikt].[FCObject_Dagbok_Närvaro_arbetsstyrka_yrkeskategorier]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
