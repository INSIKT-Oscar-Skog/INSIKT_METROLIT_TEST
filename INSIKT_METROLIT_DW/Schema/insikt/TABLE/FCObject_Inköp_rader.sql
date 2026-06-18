SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Inköp_rader](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsReadOnly] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Inköp] [int] NULL,
	[Property_InköpsnummerID] [int] NULL,
	[Property_LeverantörID] [int] NULL,
	[Property_Mål_procent] [decimal](28, 8) NULL,
	[Property_Leverans] [date] NULL,
	[Property_Ansvarig] [nvarchar](1000) NULL,
	[Property_Avser] [decimal](28, 8) NULL,
	[Property_Inköpspris] [decimal](28, 8) NULL,
	[Property_Inköpsvinst] [decimal](28, 8) NULL,
	[Property_I_prognos] [bit] NULL,
	[Property_Källa] [nvarchar](1000) NULL,
	[Property_Kontakt_Leverantör] [nvarchar](1000) NULL,
	[Property_Ansvarig_inköp] [nvarchar](1000) NULL,
	[Property_Förfrågan_skickad] [date] NULL,
	[Property_Svar_senast] [date] NULL,
	[Property_förfrågan_klar] [date] NULL,
	[Property_Förfrågan_senast] [date] NULL,
	[Property_Inköp_senast] [date] NULL,
	[Property_Inköp_klart] [date] NULL,
	[Property_Notering_rader] [nvarchar](1000) NULL,
	[Property_Status] [nvarchar](50) NULL,
	[Property_Vinst_procent] [decimal](28, 8) NULL,
	[Property_Avser_köp_av] [nvarchar](250) NULL,
 CONSTRAINT [PK_FCObject_Inköp_rader] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Inköp_rader_FCObjectID] ON [insikt].[FCObject_Inköp_rader]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Inköp_rader_FCObjectID_Unique] ON [insikt].[FCObject_Inköp_rader]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
