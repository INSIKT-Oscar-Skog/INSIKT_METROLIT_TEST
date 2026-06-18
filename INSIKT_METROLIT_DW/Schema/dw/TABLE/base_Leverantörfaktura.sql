SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_Leverantörfaktura](
	[LeverantörfakturaID] [int] IDENTITY(1,1) NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[Fakturadatum] [int] NULL,
	[Förfallodatum] [int] NULL,
	[FakturastatusID] [int] NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_LeverantörFaktura] PRIMARY KEY CLUSTERED 
(
	[LeverantörfakturaID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_LeverantörFaktura] ON [dw].[base_Leverantörfaktura]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_Leverantörfaktura] ADD  CONSTRAINT [DF__base_Leve__Creat__0955373E]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_Leverantörfaktura] ADD  CONSTRAINT [DF__base_Leve__Creat__0A495B77]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_Leverantörfaktura] ADD  CONSTRAINT [DF__base_Leve__IsDel__0B3D7FB0]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dw].[base_Leverantörfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dw_base_Leverantörfaktura_Leverantör] FOREIGN KEY([LeverantörID])
REFERENCES [dw].[base_Leverantör] ([LeverantörID])
GO
ALTER TABLE [dw].[base_Leverantörfaktura] CHECK CONSTRAINT [FK_dw_base_Leverantörfaktura_Leverantör]
GO
