SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[CurrentVersionStatus_Dev_Check](
	[VersionID] [int] NOT NULL,
	[IsNextInLine] [bit] NULL,
	[AllProcessesCompleted] [bit] NULL
) ON [PRIMARY]

GO
