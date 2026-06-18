SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[ÄTA_Installation_Helper](
	[ID] [tinyint] IDENTITY(1,1) NOT NULL,
	[Script] [nvarchar](1024) NULL,
	[Status] [nvarchar](50) NULL,
	[INSIKT_DW] [nvarchar](512) NULL,
	[INSIKT_SYS] [nvarchar](512) NULL,
	[KontoTabell] [nvarchar](512) NULL,
	[KontoIDKolumn] [nvarchar](512) NULL,
	[FCObjectTypeID_ÄTA_Be] [int] NULL,
	[FCObjectTypeID_ÄTA_rader_Be] [int] NULL,
	[FCObjectTypeID_ÄTA_UE] [int] NULL,
	[FCObjectTypeID_ÄTA_rader_UE] [int] NULL
) ON [PRIMARY]

GO
