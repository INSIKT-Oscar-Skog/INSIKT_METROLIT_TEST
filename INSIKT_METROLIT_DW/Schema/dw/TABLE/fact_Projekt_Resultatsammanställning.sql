SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Projekt_Resultatsammanställning](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NOT NULL,
	[ResultatsammanställningID] [int] NOT NULL,
	[RSBelopp] [decimal](28, 8) NULL,
	[RSKlar] [smallint] NULL,
	[AuditUser] [nvarchar](255) NULL,
	[AuditTime] [datetime] NULL,
	[ExistsInWriteTable] [bit] NOT NULL,
	[IncUpdate] [bit] NOT NULL,
	[RowTypeID] [smallint] NOT NULL,
 CONSTRAINT [PK_fact_Projekt_Resultatsammanställning] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[fact_Projekt_Resultatsammanställning] ADD  CONSTRAINT [DF_fact_Projekt_RS_ExistsInWriteTable]  DEFAULT ((0)) FOR [ExistsInWriteTable]
GO
ALTER TABLE [dw].[fact_Projekt_Resultatsammanställning] ADD  CONSTRAINT [DF_fact_Projekt_RS_IncUpdate]  DEFAULT ((0)) FOR [IncUpdate]
GO
