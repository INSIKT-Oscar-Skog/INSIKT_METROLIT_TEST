SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT](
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
	[Property_Namn_1] [nvarchar](1000) NULL,
	[Property_Namn_2] [nvarchar](1000) NULL,
	[Property_Personnummer_1] [nvarchar](1000) NULL,
	[Property_Personnummer_2] [nvarchar](1000) NULL,
	[Property_Fastighetsbeteckning] [nvarchar](1000) NULL,
	[Property_Lägenhetsnummer] [nvarchar](1000) NULL,
	[Property_BRF_Orgnr] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_Timmar_Bygg_Platssättning] [decimal](28, 8) NULL,
	[Property_Timmar_El] [decimal](28, 8) NULL,
	[Property_Timmar_Glas_Plåt] [decimal](28, 8) NULL,
	[Property_Timmar_Mark_Dränering] [decimal](28, 8) NULL,
	[Property_Timmar_Murning] [decimal](28, 8) NULL,
	[Property_Timmar_Målning_Tapetsering] [decimal](28, 8) NULL,
	[Property_Timmar_VVS] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Bygg_Platssättning] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_El] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Glas_Plåt] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Mark_Dränering] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Murning] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Målning_Tapetsering] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_VVS] [decimal](28, 8) NULL,
	[Property_Arbetskostnad_Totalt_Arbetade_Timmar] [decimal](28, 8) NULL,
	[Property_Övrig_Kostnad] [decimal](28, 8) NULL,
	[Property_Fakturans_bruttobelopp] [decimal](28, 8) NULL,
	[Property_Klar] [bit] NULL,
	[Property_Rotavdrag] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Totalt] [decimal](28, 8) NULL,
	[Property_Arbetade_Timmar_Totalt] [decimal](28, 8) NULL,
	[Property_Betalt_belopp] [decimal](28, 8) NULL,
	[Property_Begärt_belopp] [decimal](28, 8) NULL,
	[Property_Kontroll] [int] NULL,
	[Property_Timpris_Bygg] [decimal](28, 8) NULL,
	[Property_Timpris_El] [decimal](28, 8) NULL,
	[Property_Timpris_GlasPlåt] [decimal](28, 8) NULL,
	[Property_Timpris_MarkDränering] [decimal](28, 8) NULL,
	[Property_Timpris_Murning] [decimal](28, 8) NULL,
	[Property_Timpris_MålningTapetsering] [decimal](28, 8) NULL,
	[Property_Timpris_VVS] [decimal](28, 8) NULL,
	[Property_Insikt_fakturaunderlag_nr] [nvarchar](50) NULL,
	[Property_Arbetskostnad_Totalt_Arbetade_Timmar_Exkl_Moms] [decimal](28, 8) NULL,
	[Property_Matrialkostnad_Totalt_Exkl_Moms] [decimal](28, 8) NULL,
	[Property_Andel1] [decimal](28, 8) NULL,
	[Property_Avstämningsbelopp] [decimal](28, 8) NULL,
 CONSTRAINT [PK_FCObject_Fakturaunderlag_Underlag_ROT] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_ROT_ClusteredIndex] ON [insikt].[FCObject_Fakturaunderlag_Underlag_ROT]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_ROT_FCObjectID] ON [insikt].[FCObject_Fakturaunderlag_Underlag_ROT]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_ROT_FCObjectID_Unique] ON [insikt].[FCObject_Fakturaunderlag_Underlag_ROT]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_Bygg_Platssättning]  DEFAULT ((0)) FOR [Property_Timmar_Bygg_Platssättning]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_El]  DEFAULT ((0)) FOR [Property_Timmar_El]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_Glas_Plåt]  DEFAULT ((0)) FOR [Property_Timmar_Glas_Plåt]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_Mark_Dränering]  DEFAULT ((0)) FOR [Property_Timmar_Mark_Dränering]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_Murning]  DEFAULT ((0)) FOR [Property_Timmar_Murning]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_Målning_Tapetsering]  DEFAULT ((0)) FOR [Property_Timmar_Målning_Tapetsering]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Timmar_VVS]  DEFAULT ((0)) FOR [Property_Timmar_VVS]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_Bygg_Platssättning]  DEFAULT ((0)) FOR [Property_Matrialkostnad_Bygg_Platssättning]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_El]  DEFAULT ((0)) FOR [Property_Matrialkostnad_El]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_Glas_Plåt]  DEFAULT ((0)) FOR [Property_Matrialkostnad_Glas_Plåt]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_Mark_Dränering]  DEFAULT ((0)) FOR [Property_Matrialkostnad_Mark_Dränering]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_Murning]  DEFAULT ((0)) FOR [Property_Matrialkostnad_Murning]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_Målning_Tapetsering]  DEFAULT ((0)) FOR [Property_Matrialkostnad_Målning_Tapetsering]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_MK_VVS]  DEFAULT ((0)) FOR [Property_Matrialkostnad_VVS]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_ÖK_VVS]  DEFAULT ((0)) FOR [Property_Övrig_Kostnad]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Kontroll]  DEFAULT ((0)) FOR [Property_Kontroll]
GO
ALTER TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ADD  CONSTRAINT [DF_ROT_Avstämningsbelopp]  DEFAULT ((0)) FOR [Property_Avstämningsbelopp]
GO
