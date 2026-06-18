SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Dagbok_Händelser](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Datum] [int] NULL,
	[Property_Vad] [int] NULL,
	[Property_Vem] [int] NULL,
	[Property_Notering] [nvarchar](max) NULL,
	[Property_Vem_Till] [int] NULL,
	[Property_ÄTA_nr] [int] NULL,
 CONSTRAINT [PK_FCObject_Dagbok_Händelser] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Dagbok_Händelser_ClusteredIndex] ON [insikt].[FCObject_Dagbok_Händelser]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Händelser_FCObjectID] ON [insikt].[FCObject_Dagbok_Händelser]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Dagbok_Händelser_FCObjectID_Unique] ON [insikt].[FCObject_Dagbok_Händelser]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
