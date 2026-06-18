SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [Hogia].[ProjektGrupp](
	[Nr] [int] NULL,
	[Benamning] [varchar](30) NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
	[Changed] [bit] NOT NULL,
	[Row_Version] [timestamp] NOT NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
