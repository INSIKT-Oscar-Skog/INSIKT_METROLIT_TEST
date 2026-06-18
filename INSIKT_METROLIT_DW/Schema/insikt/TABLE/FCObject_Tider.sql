SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Tider](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsReadOnly] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_DatumID] [int] NULL,
	[Property_AnställdID] [int] NULL,
	[Property_Löneart] [nvarchar](1000) NULL,
	[Property_FakturaunderlagID] [nvarchar](1000) NULL,
	[Property_Kategori] [nvarchar](1000) NULL,
	[Property_Notering] [nvarchar](1000) NULL,
	[Property_Antal] [decimal](28, 8) NULL,
	[Property_Schablon] [decimal](28, 8) NULL,
	[Property_Summa] [decimal](28, 8) NULL,
	[Property_ÄTA_Lista] [nvarchar](1000) NULL,
	[Property_Apris] [decimal](28, 8) NULL,
	[Property_Belopp] [decimal](28, 8) NULL,
	[Property_KontoID] [int] NULL,
	[Property_ÄTAID] [int] NULL,
	[Property_Delning] [bit] NULL,
	[Property_Referensnyckel] [nvarchar](1000) NULL,
	[Property_Stil] [int] NULL,
 CONSTRAINT [PK_FCObject_Tider] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Tider_ClusteredIndex] ON [insikt].[FCObject_Tider]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Tider_FCObjectID] ON [insikt].[FCObject_Tider]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Tider_FCObjectID_Unique] ON [insikt].[FCObject_Tider]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
