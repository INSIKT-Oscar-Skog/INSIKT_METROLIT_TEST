SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader](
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
	[Property_Underlag_kostnader] [int] NULL,
	[Property_Referensnyckel] [nvarchar](1000) NULL,
	[Property_Datum] [date] NULL,
	[Property_KontoID] [int] NULL,
	[Property_Beskrivning] [nvarchar](1000) NULL,
	[Property_LeverantörID] [int] NULL,
	[Property_Fakturanummer] [nvarchar](1000) NULL,
	[Property_FakturaunderlagbokningstatusID] [int] NULL,
	[Property_Belopp] [decimal](28, 8) NULL,
	[Property_Ej_fakturerbart_belopp] [decimal](28, 8) NULL,
	[Property_Belopp_att_fakturera_exkl_arvode] [decimal](28, 8) NULL,
	[Property_Arvode] [decimal](28, 8) NULL,
	[Property_Belopp_att_fakturera_inkl_arvode] [decimal](28, 8) NULL,
	[Property_Löpnummer] [nvarchar](1000) NULL,
	[Property_Leverantörsnummer] [nvarchar](1000) NULL,
	[Property_Verifikationsnummer] [nvarchar](1000) NULL,
	[Property_ÄTA] [nvarchar](1000) NULL,
	[Property_Inkludera] [bit] NULL,
 CONSTRAINT [PK_FCObject_Fakturaunderlag_Underlag_Kostnadsrader] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Kostnadsrader_FCObjectID] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Kostnadsrader_FCObjectID_Unique] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
