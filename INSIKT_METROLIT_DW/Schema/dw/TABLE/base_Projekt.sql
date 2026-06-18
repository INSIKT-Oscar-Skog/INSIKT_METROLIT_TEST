SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dw].[base_Projekt](
	[ProjektID] [int] IDENTITY(1,1) NOT NULL,
	[Code] [varchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[HuvudProjektID] [int] NULL,
	[AffärsområdeCode] [int] NULL,
	[Affärsområde] [nvarchar](150) NULL,
	[DisabledAt] [datetime] NULL,
	[IsDisabled] [bit] NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_Projekt] PRIMARY KEY CLUSTERED 
(
	[ProjektID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_Projekt] ON [dw].[base_Projekt]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_Projekt] ADD  CONSTRAINT [DF__base_Proj__IsDis__5D60DB10]  DEFAULT ((0)) FOR [IsDisabled]
GO
ALTER TABLE [dw].[base_Projekt] ADD  CONSTRAINT [DF__base_Proj__Creat__5E54FF49]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_Projekt] ADD  CONSTRAINT [DF__base_Proj__Creat__5F492382]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_Projekt] ADD  CONSTRAINT [DF__base_Proj__IsDel__603D47BB]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dw].[base_Projekt]  WITH CHECK ADD  CONSTRAINT [FK_base_Projekt_base_HuvudProjekt] FOREIGN KEY([HuvudProjektID])
REFERENCES [dw].[base_HuvudProjekt] ([HuvudProjektID])
GO
ALTER TABLE [dw].[base_Projekt] CHECK CONSTRAINT [FK_base_Projekt_base_HuvudProjekt]
GO
