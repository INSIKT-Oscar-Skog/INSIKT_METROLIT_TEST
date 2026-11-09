SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Kostnadsrader_20260922](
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
	[Property_Inkludera] [bit] NULL
) ON [PRIMARY]

GO
