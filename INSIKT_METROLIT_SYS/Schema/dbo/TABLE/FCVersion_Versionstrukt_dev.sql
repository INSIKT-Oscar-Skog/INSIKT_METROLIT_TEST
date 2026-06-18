SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[FCVersion_Versionstrukt_dev](
	[ID] [int] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Description] [varchar](100) NULL,
	[FiscalYear] [int] NOT NULL,
	[IsBudget] [bit] NULL,
	[IsActiveBudget] [bit] NOT NULL,
	[IsActivePrognos] [bit] NOT NULL,
	[PreviousBudgetID] [int] NULL,
	[PreviousPrognosID] [int] NULL,
	[PrevPreviousBudgetID] [int] NULL,
	[PreviousYear] [int] NULL,
	[PrevPreviousYear] [int] NULL,
	[Month] [int] NULL,
	[PeriodMonth] [int] NULL,
	[CompanyCode] [int] NULL,
	[Type] [int] NOT NULL,
	[IDWithinType] [varchar](2) NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [smalldatetime] NULL,
	[Attribute1] [varchar](50) NULL,
	[Attribute2] [varchar](50) NULL,
	[Attribute3] [varchar](50) NULL,
	[NrOfLockedPeriods] [int] NULL,
	[ModifiedBy] [int] NULL,
	[ModifiedDate] [smalldatetime] NULL,
	[FCVersionCategoryID] [int] NULL,
	[SortOrder] [int] NULL,
	[IsDeleted] [bit] NOT NULL,
	[OpenForSuperUsers] [bit] NULL,
	[OnlyAvailableToSuperUsers] [bit] NULL,
	[OriginVersionID] [int] NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
