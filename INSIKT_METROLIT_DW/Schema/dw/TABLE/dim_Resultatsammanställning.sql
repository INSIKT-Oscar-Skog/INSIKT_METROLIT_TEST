SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[dim_Resultatsammanställning](
	[L0_ID] [int] NOT NULL,
	[L0_DisplayName] [nvarchar](500) NULL,
	[L0_Sort] [bigint] NOT NULL,
	[L1_ID] [int] NOT NULL,
	[L1_DisplayName] [nvarchar](500) NULL,
	[L1_Sort] [bigint] NOT NULL,
	[Resultatsammanställning_LeafID] [int] NOT NULL,
	[Resultatstruktur_Code] [nvarchar](50) NULL,
	[Resultatstruktur_DisplayName] [nvarchar](150) NULL,
	[Resultatsammanställning_Code] [nvarchar](50) NULL,
	[Resultatsammanställning_DisplayName] [nvarchar](150) NULL,
	[ResultatsammanställningID] [int] NOT NULL,
	[ResultatstrukturID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Resultatsammanställning] PRIMARY KEY CLUSTERED 
(
	[ResultatsammanställningID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[dim_Resultatsammanställning] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Resultatsammanställning] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Resultatsammanställning]  WITH CHECK ADD  CONSTRAINT [FK_dim_Resultatsammanställning_Resultatsammanställning] FOREIGN KEY([ResultatsammanställningID])
REFERENCES [dw].[base_Resultatsammanställning] ([ResultatsammanställningID])
GO
ALTER TABLE [dw].[dim_Resultatsammanställning] CHECK CONSTRAINT [FK_dim_Resultatsammanställning_Resultatsammanställning]
GO
ALTER TABLE [dw].[dim_Resultatsammanställning]  WITH CHECK ADD  CONSTRAINT [FK_dim_Resultatsammanställning_Resultatstruktur] FOREIGN KEY([ResultatstrukturID])
REFERENCES [dw].[base_Resultatstruktur] ([ResultatstrukturID])
GO
ALTER TABLE [dw].[dim_Resultatsammanställning] CHECK CONSTRAINT [FK_dim_Resultatsammanställning_Resultatstruktur]
GO
