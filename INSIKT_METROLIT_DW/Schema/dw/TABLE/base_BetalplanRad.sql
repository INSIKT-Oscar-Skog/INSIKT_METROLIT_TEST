SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_BetalplanRad](
	[BetalplanRadID] [int] IDENTITY(1,1) NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL,
	[Beräknad] [bit] NULL,
	[SortOrder] [int] NULL,
 CONSTRAINT [PK_dw_base_BetalplanRad] PRIMARY KEY CLUSTERED 
(
	[BetalplanRadID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_dw_base_BetalplanRad] ON [dw].[base_BetalplanRad]
(
	[Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dw].[base_BetalplanRad] ADD  CONSTRAINT [DF__base_Beta__Creat__4F9CCB9E]  DEFAULT (suser_name()) FOR [CreatedBy]
GO
ALTER TABLE [dw].[base_BetalplanRad] ADD  CONSTRAINT [DF__base_Beta__Creat__5090EFD7]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dw].[base_BetalplanRad] ADD  CONSTRAINT [DF__base_Beta__IsDel__51851410]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dw].[base_BetalplanRad] ADD  CONSTRAINT [DF_base_BetalplanRad_Beräknad]  DEFAULT ((0)) FOR [Beräknad]
GO
