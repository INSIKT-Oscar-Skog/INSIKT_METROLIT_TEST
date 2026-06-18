SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FCProjectCalcStep_backup1030_MBAB42_New](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCProjectCalcStepTypeID] [int] NOT NULL,
	[FCProjectCalcProcessID] [int] NOT NULL,
	[Order] [int] NOT NULL,
	[FinishedDate] [datetime] NULL,
	[FinishedBy] [int] NULL,
	[IsFinished] [int] NOT NULL
) ON [PRIMARY]

GO
