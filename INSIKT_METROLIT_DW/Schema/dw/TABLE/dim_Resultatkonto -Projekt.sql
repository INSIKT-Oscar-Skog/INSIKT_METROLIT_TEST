SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dw].[dim_Resultatkonto -Projekt](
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
	[L5_ID] [int] NOT NULL,
	[L5_DisplayName] [nvarchar](500) NULL,
	[L5_Sort] [bigint] NOT NULL,
	[Resultatkonto -Projekt_LeafID] [int] NOT NULL,
	[Konto_Code] [varchar](8) NULL,
	[Konto_DisplayName] [nvarchar](150) NULL,
	[KontoID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Resultatkonto -Projekt] PRIMARY KEY CLUSTERED 
(
	[KontoID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
ALTER TABLE [dw].[dim_Resultatkonto -Projekt] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Resultatkonto -Projekt] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Resultatkonto -Projekt]  WITH CHECK ADD  CONSTRAINT [FK_dim_Resultatkonto -Projekt_Konto] FOREIGN KEY([KontoID])
REFERENCES [dw].[base_Konto] ([KontoID])
GO
ALTER TABLE [dw].[dim_Resultatkonto -Projekt] CHECK CONSTRAINT [FK_dim_Resultatkonto -Projekt_Konto]
GO
