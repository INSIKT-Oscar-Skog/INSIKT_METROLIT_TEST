SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Wikells](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Kapitel] [nvarchar](1000) NULL,
	[Property_Kalkylpost] [nvarchar](1000) NULL,
	[Property_Identitet] [nvarchar](1000) NULL,
	[Property_Sorteringssiffra] [nvarchar](1000) NULL,
	[Property_ArtikelNr] [nvarchar](1000) NULL,
	[Property_Benämning] [nvarchar](1000) NULL,
	[Property_Mängd] [decimal](28, 8) NULL,
	[Property_Enhet] [nvarchar](1000) NULL,
	[Property_Material] [nvarchar](1000) NULL,
	[Property_Grossist] [nvarchar](1000) NULL,
	[Property_Tid] [nvarchar](1000) NULL,
	[Property_UE] [decimal](28, 8) NULL,
	[Property_Rabatt] [decimal](28, 8) NULL,
	[Property_Spill] [nvarchar](1000) NULL,
	[Property_Yrke] [nvarchar](1000) NULL,
	[Property_Konto] [nvarchar](1000) NULL,
	[Property_PE_Konto] [nvarchar](1000) NULL,
	[Property_P2_Konto] [nvarchar](1000) NULL,
	[Property_Vikt] [nvarchar](1000) NULL,
	[Property_Viktklass] [nvarchar](1000) NULL,
	[Property_kg_CO2e] [nvarchar](1000) NULL,
	[Property_CO2klass] [nvarchar](1000) NULL,
	[Property_Kontomappning] [int] NULL,
 CONSTRAINT [PK_FCObject_Wikells] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Wikells_FCObjectID] ON [insikt].[FCObject_Wikells]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Wikells_FCObjectID_Unique] ON [insikt].[FCObject_Wikells]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
