SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_Kundfaktura](
	[KundfakturaID] [int] IDENTITY(1,1) NOT NULL,
	[KundID] [int] NOT NULL,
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
 CONSTRAINT [PK_dw_base_Kundfaktura] PRIMARY KEY CLUSTERED 
(
	[KundfakturaID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_Kundfaktura] ON [dw].[base_Kundfaktura]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_Kundfaktura] ADD  CONSTRAINT [DF__base_Kund__Creat__0CF0BDF8]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_Kundfaktura] ADD  CONSTRAINT [DF__base_Kund__Creat__0DE4E231]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_Kundfaktura] ADD  CONSTRAINT [DF__base_Kund__IsDel__0ED9066A]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dw].[base_Kundfaktura]  WITH CHECK ADD  CONSTRAINT [FK_dw_base_Kundfaktura_Kund] FOREIGN KEY([KundID])
REFERENCES [dw].[base_Kund] ([KundID])
GO
ALTER TABLE [dw].[base_Kundfaktura] CHECK CONSTRAINT [FK_dw_base_Kundfaktura_Kund]
GO
