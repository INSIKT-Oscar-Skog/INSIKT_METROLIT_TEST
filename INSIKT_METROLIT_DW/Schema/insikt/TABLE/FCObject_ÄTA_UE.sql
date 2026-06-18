SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_ÄTA_UE](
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
	[Property_Nr] [int] NULL,
	[Property_Namn] [nvarchar](1000) NULL,
	[Property_Beskrivning] [nvarchar](max) NULL,
	[Property_ÄTA_Be] [int] NULL,
	[Property_Aviserat_datum] [date] NULL,
	[Property_Besked_senast] [date] NULL,
	[Property_Besked_erhållet] [date] NULL,
	[Property_Status] [nvarchar](1000) NULL,
	[Property_Nettosumma] [int] NULL,
	[Property_Arvode] [decimal](28, 8) NULL,
	[Property_Debiterbart_belopp] [int] NULL,
	[Property_Utfall] [nvarchar](1000) NULL,
	[Property_I_prognos] [bit] NULL,
 CONSTRAINT [PK_FCObject_ÄTA_UE] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_ÄTA_UE_ClusteredIndex] ON [insikt].[FCObject_ÄTA_UE]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_UE_FCObjectID] ON [insikt].[FCObject_ÄTA_UE]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_ÄTA_UE_ID] ON [insikt].[FCObject_ÄTA_UE]
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
