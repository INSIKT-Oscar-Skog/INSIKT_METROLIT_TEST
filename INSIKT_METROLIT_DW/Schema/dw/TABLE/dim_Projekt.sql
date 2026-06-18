SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dw].[dim_Projekt](
	[L0_ID] [int] NOT NULL,
	[L0_DisplayName] [nvarchar](500) NULL,
	[L0_Sort] [bigint] NOT NULL,
	[L1_ID] [int] NOT NULL,
	[L1_DisplayName] [nvarchar](500) NULL,
	[L1_Sort] [bigint] NOT NULL,
	[L2_ID] [int] NOT NULL,
	[L2_DisplayName] [nvarchar](500) NULL,
	[L2_Sort] [bigint] NOT NULL,
	[L3_ID] [int] NOT NULL,
	[L3_DisplayName] [nvarchar](500) NULL,
	[L3_Sort] [bigint] NOT NULL,
	[L4_ID] [int] NOT NULL,
	[L4_DisplayName] [nvarchar](500) NULL,
	[L4_Sort] [bigint] NOT NULL,
	[Projekt_LeafID] [int] NOT NULL,
	[Projekt_DisplayName] [nvarchar](150) NULL,
	[Projekt_Sort] [nvarchar](150) NULL,
	[Projekt_Code] [varchar](50) NULL,
	[HuvudProjekt_Code] [nvarchar](50) NULL,
	[HuvudProjekt_DisplayName] [nvarchar](150) NULL,
	[HuvudProjektID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Projekt] PRIMARY KEY CLUSTERED 
(
	[ProjektID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
ALTER TABLE [dw].[dim_Projekt] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Projekt] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Projekt]  WITH CHECK ADD  CONSTRAINT [FK_dim_Projekt_HuvudProjekt] FOREIGN KEY([HuvudProjektID])
REFERENCES [dw].[base_HuvudProjekt] ([HuvudProjektID])
GO
ALTER TABLE [dw].[dim_Projekt] CHECK CONSTRAINT [FK_dim_Projekt_HuvudProjekt]
GO
ALTER TABLE [dw].[dim_Projekt]  WITH CHECK ADD  CONSTRAINT [FK_dim_Projekt_Projekt] FOREIGN KEY([ProjektID])
REFERENCES [dw].[base_Projekt] ([ProjektID])
GO
ALTER TABLE [dw].[dim_Projekt] CHECK CONSTRAINT [FK_dim_Projekt_Projekt]
GO
