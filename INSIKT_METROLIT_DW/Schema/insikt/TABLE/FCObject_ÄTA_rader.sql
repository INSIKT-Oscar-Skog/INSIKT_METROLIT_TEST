SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_ÄTA_rader](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Nr] [int] NULL,
	[Property_ÄTA] [int] NULL,
	[Property_Namn] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_Konto] [int] NULL,
	[Property_Enhet] [int] NULL,
	[Property_Antal] [decimal](28, 8) NULL,
	[Property_Arvode] [decimal](28, 8) NULL,
	[Property_Enhetspris] [int] NULL,
	[Property_Nettosumma] [int] NULL,
	[Property_Debiterbart_belopp] [int] NULL,
	[Property_LinkedObjectReferenceID] [int] NULL,
	[Property_LinkedObjectTypeReferenceID] [int] NULL,
	[Property_Kategori] [nvarchar](1000) NULL,
	[Property_StilÄTA] [int] NULL,
	[Property_Fakturanummer] [nvarchar](1000) NULL,
 CONSTRAINT [PK_FCObject_ÄTA_rader_Be] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_ÄTA_rader_Be_ClusteredIndex] ON [insikt].[FCObject_ÄTA_rader]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_rader_Be_FCObjectID] ON [insikt].[FCObject_ÄTA_rader]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_rader_Be_ID] ON [insikt].[FCObject_ÄTA_rader]
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
