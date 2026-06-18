SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[dim_Fakturastatus](
	[L0_ID] [int] NOT NULL,
	[L0_DisplayName] [nvarchar](500) NULL,
	[L0_Sort] [bigint] NOT NULL,
	[Fakturastatus_LeafID] [int] NOT NULL,
	[Fakturastatus_DisplayName] [nvarchar](150) NULL,
	[FakturastatusID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Fakturastatus] PRIMARY KEY CLUSTERED 
(
	[FakturastatusID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[dim_Fakturastatus] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Fakturastatus] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Fakturastatus]  WITH CHECK ADD  CONSTRAINT [FK_dim_Fakturastatus_Fakturastatus] FOREIGN KEY([FakturastatusID])
REFERENCES [dw].[base_Fakturastatus] ([FakturastatusID])
GO
ALTER TABLE [dw].[dim_Fakturastatus] CHECK CONSTRAINT [FK_dim_Fakturastatus_Fakturastatus]
GO
