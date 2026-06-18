SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Projektkalkyl_Periodisering_Planning_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[KontoID] [int] NOT NULL,
	[Periodiseringsmetod] [int] NULL,
	[Startdatum] [int] NULL,
	[Slutdatum] [int] NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[ExistsInWriteTable] [bit] NOT NULL,
	[IncUpdate] [bit] NOT NULL,
	[RowTypeID] [smallint] NOT NULL
) ON [PRIMARY]

GO
