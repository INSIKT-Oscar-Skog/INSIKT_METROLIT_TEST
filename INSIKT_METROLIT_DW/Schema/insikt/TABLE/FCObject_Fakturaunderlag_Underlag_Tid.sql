SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Tid](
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
	[Property_Namn] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](1000) NULL,
	[Property_FakturaunderlagstatusID] [int] NULL,
	[Property_Antal] [decimal](28, 8) NULL,
	[Property_Ej_fakturerbar_tid] [decimal](28, 8) NULL,
	[Property_Fakturerbar_tid] [decimal](28, 8) NULL,
	[Property_Belopp_att_fakturera] [decimal](28, 8) NULL,
	[Property_Klar] [bit] NULL,
	[Property_Insikt_fakturaunderlag_nr] [nvarchar](50) NULL,
 CONSTRAINT [PK_FCObject_Fakturaunderlag_Underlag_Tid] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Tid_FCObjectID] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Tid]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Tid_FCObjectID_Unique] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Tid]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
