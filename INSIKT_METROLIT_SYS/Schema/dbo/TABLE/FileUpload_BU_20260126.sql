SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FileUpload_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Comment] [nvarchar](max) NULL,
	[StatusID] [int] NOT NULL,
	[FileTypeID] [int] NOT NULL,
	[DocumentID] [int] NOT NULL,
	[FCProcessID] [int] NULL,
	[FCProjectID] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
