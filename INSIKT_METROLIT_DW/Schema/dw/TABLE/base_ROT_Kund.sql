SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_ROT_Kund](
	[ROT_KundID] [int] IDENTITY(1,1) NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[KundID] [int] NOT NULL,
	[Namn 1] [nvarchar](100) NULL,
	[Namn 2] [nvarchar](100) NULL,
	[Namn 3] [nvarchar](100) NULL,
	[Personnummer 1] [nvarchar](20) NULL,
	[Personnummer 2] [nvarchar](20) NULL,
	[Personnummer 3] [nvarchar](20) NULL,
	[Fastighetsbeteckning] [nvarchar](100) NULL,
	[Lägenhetsnummer] [nvarchar](100) NULL,
	[BRF Org nr] [nvarchar](100) NULL,
	[Andel 1] [decimal](28, 8) NULL,
	[Andel 2] [decimal](28, 8) NULL,
	[Andel 3] [decimal](28, 8) NULL,
	[Flatnr] [nvarchar](50) NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_ROT_Kund] PRIMARY KEY CLUSTERED 
(
	[ROT_KundID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_ROT_Kund] ON [dw].[base_ROT_Kund]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_ROT_Kund] ADD  DEFAULT ((-12)) FOR [KundID]
GO
ALTER TABLE [dw].[base_ROT_Kund] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_ROT_Kund] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_ROT_Kund] ADD  DEFAULT ((0)) FOR [IsDeleted]
GO
