SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_HuvudProjekt](
	[HuvudProjektID] [int] IDENTITY(1,1) NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[AffärsområdeCode] [nvarchar](50) NULL,
	[Affärsområde] [nvarchar](150) NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_HuvudProjekt] PRIMARY KEY CLUSTERED 
(
	[HuvudProjektID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_HuvudProjekt] ON [dw].[base_HuvudProjekt]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_HuvudProjekt] ADD  CONSTRAINT [DF__base_Huvu__Creat__37BB206C]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_HuvudProjekt] ADD  CONSTRAINT [DF__base_Huvu__Creat__38AF44A5]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_HuvudProjekt] ADD  CONSTRAINT [DF__base_Huvu__IsDel__39A368DE]  DEFAULT ((0)) FOR [IsDeleted]
GO
