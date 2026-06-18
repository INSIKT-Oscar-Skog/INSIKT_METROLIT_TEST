SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_Resultatsammanställning](
	[ResultatsammanställningID] [int] IDENTITY(1,1) NOT NULL,
	[ResultatstrukturID] [int] NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
 CONSTRAINT [PK_dw_base_Resultatsammanställning] PRIMARY KEY CLUSTERED 
(
	[ResultatsammanställningID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_Resultatsammanställning] ON [dw].[base_Resultatsammanställning]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_Resultatsammanställning] ADD  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_Resultatsammanställning] ADD  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_Resultatsammanställning] ADD  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dw].[base_Resultatsammanställning]  WITH CHECK ADD  CONSTRAINT [FK_dw_base_Resultatsammanställning_Resultatstruktur] FOREIGN KEY([ResultatstrukturID])
REFERENCES [dw].[base_Resultatstruktur] ([ResultatstrukturID])
GO
ALTER TABLE [dw].[base_Resultatsammanställning] CHECK CONSTRAINT [FK_dw_base_Resultatsammanställning_Resultatstruktur]
GO
