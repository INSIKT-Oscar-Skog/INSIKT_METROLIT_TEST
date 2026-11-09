SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Dagbok](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Vecka] [int] NULL,
	[Property_Datum] [int] NULL,
	[Property_Godkänd] [bit] NULL,
	[Property_Godkänd_Av] [int] NULL,
	[Property_Godkänd_Tid] [int] NULL,
	[Property_Godkänd_Datum] [int] NULL,
	[Property_Temp] [int] NULL,
	[Property_Väder] [int] NULL,
	[Property_Tid] [int] NULL,
	[Property_Vind] [int] NULL,
	[Property_Kopiera_från_fg_dag] [bit] NULL,
	[Property_notering] [nvarchar](1000) NULL,
	[Property_Kopiera_Dag] [int] NULL,
 CONSTRAINT [PK_FCObject_Dagbok] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Dagbok_ClusteredIndex] ON [insikt].[FCObject_Dagbok]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Dagbok_FCObjectID] ON [insikt].[FCObject_Dagbok]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Dagbok_FCObjectID_Unique] ON [insikt].[FCObject_Dagbok]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
