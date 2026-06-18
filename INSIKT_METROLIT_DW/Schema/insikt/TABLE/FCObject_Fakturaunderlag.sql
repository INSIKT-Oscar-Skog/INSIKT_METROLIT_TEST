SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag](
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
	[Property_Nr] [int] NULL,
	[Property_Fakturanummer] [nvarchar](1000) NULL,
	[Property_Namn] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_FakturaunderlagstatusID] [int] NULL,
	[Property_KundID] [int] NULL,
	[Property_Er_referens] [nvarchar](1000) NULL,
	[Property_Vår_referens] [int] NULL,
	[Property_FakturaunderlagbetalningsvilkorID] [int] NULL,
	[Property_Belopp_att_fakturera] [decimal](28, 8) NULL,
	[Property_Skicka] [bit] NULL,
	[Property_Internt_fakturanummer] [nvarchar](1000) NULL,
	[Property_Intern_kommentar] [nvarchar](max) NULL,
	[Property_Märkning] [nvarchar](1000) NULL,
	[Property_Fakturaadress] [nvarchar](1000) NULL,
	[Property_Artikelnummer] [int] NULL,
	[Property_Kundtyp] [int] NULL,
	[Property_Motpart] [int] NULL,
 CONSTRAINT [PK_FCObject_Fakturaunderlag] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_FCObjectID] ON [insikt].[FCObject_Fakturaunderlag]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_FCObjectID_Unique] ON [insikt].[FCObject_Fakturaunderlag]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
