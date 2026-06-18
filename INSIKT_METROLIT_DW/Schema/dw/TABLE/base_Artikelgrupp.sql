SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_Artikelgrupp](
	[ArtikelgruppID] [int] IDENTITY(1,1) NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[Momskod] [nvarchar](10) NULL,
	[Moms] [decimal](18, 8) NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_Artikelgrupp] PRIMARY KEY CLUSTERED 
(
	[ArtikelgruppID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_Artikelgrupp] ON [dw].[base_Artikelgrupp]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_Artikelgrupp] ADD  CONSTRAINT [DF__base_Arti__Creat__29F7DC51]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_Artikelgrupp] ADD  CONSTRAINT [DF__base_Arti__Creat__2AEC008A]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_Artikelgrupp] ADD  CONSTRAINT [DF__base_Arti__IsDel__2BE024C3]  DEFAULT ((0)) FOR [IsDeleted]
GO
