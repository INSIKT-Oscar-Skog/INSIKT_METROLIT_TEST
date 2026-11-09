SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Kostnader_20260922](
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
	[HasChanged] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
