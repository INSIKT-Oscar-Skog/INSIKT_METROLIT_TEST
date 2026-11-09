SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader_20260609](
	[ID] [int] NOT NULL,
	[FCObjectID] [int] NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [varchar](23) NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [varchar](23) NULL,
	[IsExternal] [int] NULL,
	[IsReadOnly] [int] NULL,
	[IsDeleted] [int] NOT NULL,
	[Property_Underlag_kostnader] [int] NOT NULL,
	[Property_Referensnyckel] [varchar](12) NOT NULL,
	[Property_Datum] [varchar](10) NOT NULL,
	[Property_KontoID] [int] NOT NULL,
	[Property_Beskrivning] [numeric](12, 0) NOT NULL,
	[Property_LeverantörID] [int] NOT NULL,
	[Property_Fakturanummer] [numeric](12, 0) NOT NULL,
	[Property_FakturaunderlagbokningstatusID] [int] NOT NULL,
	[Property_Belopp] [varchar](18) NOT NULL,
	[Property_Ej_fakturerbart_belopp] [int] NULL,
	[Property_Belopp_att_fakturera_exkl_arvode] [varchar](18) NOT NULL,
	[Property_Arvode] [varchar](10) NOT NULL,
	[Property_Belopp_att_fakturera_inkl_arvode] [varchar](18) NOT NULL,
	[Property_Löpnummer] [int] NOT NULL,
	[Property_Leverantörsnummer] [int] NULL,
	[Property_Verifikationsnummer] [int] NULL,
	[Property_ÄTA] [varchar](1) NOT NULL,
	[Property_Inkludera] [int] NOT NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
