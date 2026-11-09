SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_ÄTA](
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
	[IsReadOnly] [bit] NULL,
	[Property_Nr] [nvarchar](50) NULL,
	[Property_Namn] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_Aviserat_datum] [date] NULL,
	[Property_Besked_senast] [date] NULL,
	[Property_Besked_erhållet] [date] NULL,
	[Property_Status] [nvarchar](1000) NULL,
	[Property_Nettosumma] [int] NULL,
	[Property_Debiterbart_belopp] [int] NULL,
	[Property_Utfall] [int] NULL,
	[Property_I_prognos] [bit] NULL,
	[Property_Upprättad_av] [int] NULL,
	[Property_Upprättad] [date] NULL,
	[Property_Reviderad] [date] NULL,
	[Property_Typ_av_avvikelse] [nvarchar](50) NULL,
	[Property_Tidsförlängning] [nvarchar](50) NULL,
	[Property_Förlängning_med_antal_dagar] [nvarchar](100) NULL,
	[Property_Beslutsstatus] [nvarchar](50) NULL,
	[Property_Utförandestatus] [nvarchar](50) NULL,
	[Property_Ekonomistatus] [nvarchar](50) NULL,
	[Property_Beställare] [int] NULL,
	[Property_Underrättelse_gjord_till] [int] NULL,
	[Property_Datum_underrättelse_skickad] [date] NULL,
	[Property_Underrättelse_per] [nvarchar](50) NULL,
	[Property_Besked_senast_beställare] [date] NULL,
	[Property_Orsak] [nvarchar](50) NULL,
	[Property_Förslag_till_åtgärd] [nvarchar](max) NULL,
	[Property_Position_läge_plats] [nvarchar](max) NULL,
	[Property_Vem_beställde] [int] NULL,
	[Property_Datum_svar_på_beställning] [date] NULL,
	[Property_Skriftlig_beställning_mottagen] [nvarchar](50) NULL,
	[Property_Debiteringsform] [nvarchar](50) NULL,
	[Property_Bedömd_kostnad] [decimal](28, 8) NULL,
	[Property_Offererat] [decimal](28, 8) NULL,
	[Property_Avtalat] [decimal](28, 8) NULL,
	[Property_Fakturerat] [decimal](28, 8) NULL,
	[Property_Intäktsjustering] [decimal](28, 8) NULL,
	[Property_Fakturaunderlag] [nvarchar](1000) NULL,
	[Property_ÄTAtypID] [int] NULL,
	[Property_Skrivskyddad] [bit] NULL,
	[Property_Fakt_Märke] [nvarchar](250) NULL,
	[Property_Kvar_att_fakturera] [int] NULL,
	[Property_Anteckning] [nvarchar](250) NULL,
	[Property_Beställning_gjord_datum] [date] NULL,
	[Property_Sortering] [int] NULL,
	[Property_Besked] [nvarchar](1000) NULL,
 CONSTRAINT [PK_FCObject_ÄTA_Be] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_ÄTA_Be_ClusteredIndex] ON [insikt].[FCObject_ÄTA]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_Be_FCObjectID] ON [insikt].[FCObject_ÄTA]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_Be_ID] ON [insikt].[FCObject_ÄTA]
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
