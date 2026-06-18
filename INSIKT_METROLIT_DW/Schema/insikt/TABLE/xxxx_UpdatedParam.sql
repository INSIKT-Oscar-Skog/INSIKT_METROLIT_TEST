SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[xxxx_UpdatedParam](
	[FCObjectRadID] [int] NULL,
	[EventName] [nvarchar](50) NULL,
	[FCObjectID] [int] NULL,
	[FCVersionID] [int] NULL,
	[KontoMappning] [int] NULL,
	[Old_KontoMappning] [int] NULL,
	[UE] [decimal](28, 8) NULL,
	[Old_UE] [decimal](28, 8) NULL,
	[Summa] [decimal](28, 8) NULL,
	[Old_Summa] [decimal](28, 8) NULL
) ON [PRIMARY]

GO
