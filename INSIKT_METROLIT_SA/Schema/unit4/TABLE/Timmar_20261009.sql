SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Timmar_20261009](
	[amount] [nvarchar](50) NOT NULL,
	[comment] [nvarchar](max) NULL,
	[date] [datetime] NOT NULL,
	[employeeId] [nvarchar](20) NOT NULL,
	[firstName] [nvarchar](50) NOT NULL,
	[lastName] [nvarchar](100) NOT NULL,
	[projectNumber] [nvarchar](20) NOT NULL,
	[salaryType] [nvarchar](50) NOT NULL,
	[updatedAt] [datetime] NOT NULL,
	[id] [int] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
