SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Inköp](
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
	[Property_Kontogruppering] [nvarchar](1000) NULL,
	[Property_KontoID] [int] NULL,
	[Property_Konto_DisplayName] [nvarchar](1000) NULL,
	[Property_Kalkyl] [decimal](28, 8) NULL,
	[Property_Kvar] [decimal](28, 8) NULL,
	[Property_Antal_Köp] [int] NULL,
	[Property_Inköpspris] [decimal](28, 8) NULL,
	[Property_Inköpsvinst] [decimal](28, 8) NULL,
	[Property_Avser] [decimal](28, 8) NULL,
	[Property_Målpris] [decimal](28, 8) NULL,
	[Property_Notering] [nvarchar](1000) NULL,
	[Property_Inköpsvinst_Stil] [int] NULL,
 CONSTRAINT [PK_FCObject_Inköp] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Inköp_FCObjectID] ON [insikt].[FCObject_Inköp]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Inköp_FCObjectID_Unique] ON [insikt].[FCObject_Inköp]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
