SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[__ActionJusterProjektKalkylKontoMappning](
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NULL,
	[Property_Benämning] [nvarchar](1000) NULL,
	[Property_Kategori] [nvarchar](1000) NULL,
	[Property_Kontomappning] [int] NULL
) ON [PRIMARY]

GO
