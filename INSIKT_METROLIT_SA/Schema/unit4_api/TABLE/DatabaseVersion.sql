SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [unit4_api].[DatabaseVersion](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Version] [varchar](20) NOT NULL,
	[InstalledDate] [datetime] NOT NULL,
	[InstalledBy] [nvarchar](512) NOT NULL,
	[IsCurrent] [bit] NOT NULL,
 CONSTRAINT [PK_unit4_api_DatabaseVersion] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_unit4_api_DatabaseVersion_IsCurrent_Version] ON [unit4_api].[DatabaseVersion]
(
	[IsCurrent] ASC,
	[Version] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [unit4_api].[DatabaseVersion] ADD  CONSTRAINT [DF_unit4_api_DatabaseVersion_InstalledDate]  DEFAULT (getutcdate()) FOR [InstalledDate]
GO
ALTER TABLE [unit4_api].[DatabaseVersion] ADD  CONSTRAINT [DF_unit4_api_DatabaseVersion_InstalledBy]  DEFAULT (suser_name()) FOR [InstalledBy]
GO
