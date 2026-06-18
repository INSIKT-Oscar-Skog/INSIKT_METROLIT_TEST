SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[dim_Leverantörfaktura](
	[L0_ID] [int] NOT NULL,
	[L0_DisplayName] [nvarchar](500) NULL,
	[L0_Sort] [bigint] NOT NULL,
	[L1_ID] [int] NOT NULL,
	[L1_DisplayName] [nvarchar](500) NULL,
	[L1_Sort] [bigint] NOT NULL,
	[Leverantörfaktura_LeafID] [int] NOT NULL,
	[Leverantörfaktura_DisplayName] [nvarchar](150) NULL,
	[LeverantörfakturaID] [int] NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_dim_Leverantörfaktura] PRIMARY KEY CLUSTERED 
(
	[LeverantörfakturaID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dw].[dim_Leverantörfaktura] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[dim_Leverantörfaktura] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[dim_Leverantörfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dim_Leverantörfaktura_Leverantör] FOREIGN KEY([LeverantörID])
REFERENCES [dw].[base_Leverantör] ([LeverantörID])
GO
ALTER TABLE [dw].[dim_Leverantörfaktura] CHECK CONSTRAINT [FK_dim_Leverantörfaktura_Leverantör]
GO
ALTER TABLE [dw].[dim_Leverantörfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dim_Leverantörfaktura_Leverantörfaktura] FOREIGN KEY([LeverantörfakturaID])
REFERENCES [dw].[base_Leverantörfaktura] ([LeverantörfakturaID])
GO
ALTER TABLE [dw].[dim_Leverantörfaktura] CHECK CONSTRAINT [FK_dim_Leverantörfaktura_Leverantörfaktura]
GO
