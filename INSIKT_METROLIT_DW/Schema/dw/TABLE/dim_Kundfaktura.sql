SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[dim_Kundfaktura](
	[L0_ID] [int] NOT NULL,
	[L0_DisplayName] [nvarchar](500) NULL,
	[L0_Sort] [bigint] NOT NULL,
	[L1_ID] [int] NOT NULL,
	[L1_DisplayName] [nvarchar](500) NULL,
	[L1_Sort] [bigint] NOT NULL,
	[Kundfaktura_LeafID] [int] NOT NULL,
	[Kundfaktura_DisplayName] [nvarchar](150) NULL,
	[KundfakturaID] [int] NOT NULL,
	[KundID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Kundfaktura] PRIMARY KEY CLUSTERED 
(
	[KundfakturaID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[dim_Kundfaktura] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Kundfaktura] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Kundfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dim_Kundfaktura_Kund] FOREIGN KEY([KundID])
REFERENCES [dw].[base_Kund] ([KundID])
GO
ALTER TABLE [dw].[dim_Kundfaktura] CHECK CONSTRAINT [FK_dim_Kundfaktura_Kund]
GO
ALTER TABLE [dw].[dim_Kundfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dim_Kundfaktura_Kundfaktura] FOREIGN KEY([KundfakturaID])
REFERENCES [dw].[base_Kundfaktura] ([KundfakturaID])
GO
ALTER TABLE [dw].[dim_Kundfaktura] CHECK CONSTRAINT [FK_dim_Kundfaktura_Kundfaktura]
GO
