SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Kostnader](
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
	[Property_Bokningsstatus] [nvarchar](1000) NULL,
	[Property_LeverantörID] [int] NULL,
	[Property_Leverantörsnummer] [nvarchar](1000) NULL,
	[Property_Fakturanummer] [nvarchar](1000) NULL,
	[Property_Löpnummer] [nvarchar](1000) NULL,
	[Property_FakturaunderlagID] [nvarchar](1000) NULL,
	[Property_Notering] [nvarchar](1000) NULL,
	[Property_Summa] [decimal](28, 8) NULL,
	[Property_ÄTA_Lista] [nvarchar](1000) NULL,
	[Property_Arvode] [decimal](28, 8) NULL,
	[Property_Belopp] [decimal](28, 8) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_AVV1] [nvarchar](1000) NULL,
	[Property_ÄTAID] [int] NULL,
	[Property_Delning] [bit] NULL,
	[Property_KontoID] [int] NULL,
	[Property_Verifikationsnummer] [nvarchar](1000) NULL,
	[Property_Referensnyckel] [nvarchar](255) NULL,
	[Property_ResurstypID] [int] NULL,
	[Property_Resurstyp_StyleID] [int] NULL,
	[HasChanged] [bit] NULL,
	[Property_VerifikationstypID] [int] NULL,
 CONSTRAINT [PK_FCObject_Kostnader] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Kostnader_ClusteredIndex] ON [insikt].[FCObject_Kostnader]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Kostnader_FCObjectID] ON [insikt].[FCObject_Kostnader]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Kostnader_FCObjectID_Unique] ON [insikt].[FCObject_Kostnader]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [insikt].[FCObject_Kostnader] ADD  DEFAULT ('') FOR [Property_Referensnyckel]
GO
ALTER TABLE [insikt].[FCObject_Kostnader] ADD  CONSTRAINT [DF_FCObject_Kostnader_HasChanged]  DEFAULT ((0)) FOR [HasChanged]
GO
ALTER TABLE [insikt].[FCObject_Kostnader] ADD  CONSTRAINT [DEFAULT_FCObject_Kostnader_Property_VerifikationstypID]  DEFAULT ((-26)) FOR [Property_VerifikationstypID]
GO
