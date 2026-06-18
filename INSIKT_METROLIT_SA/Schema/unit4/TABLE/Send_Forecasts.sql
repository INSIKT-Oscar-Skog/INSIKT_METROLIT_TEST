SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_Forecasts](
	[client] [nvarchar](100) NOT NULL,
	[version] [nvarchar](100) NOT NULL,
	[transactionId] [int] NOT NULL,
	[deleteFlag] [bit] NOT NULL,
	[account] [nvarchar](100) NOT NULL,
	[att1Id] [nvarchar](50) NULL,
	[att2Id] [nvarchar](50) NULL,
	[att4Id] [nvarchar](50) NULL,
	[curAmount] [int] NOT NULL,
	[currency] [nvarchar](50) NULL,
	[description] [nvarchar](250) NULL,
	[dim1] [nvarchar](100) NULL,
	[dim2] [nvarchar](100) NULL,
	[dim4] [nvarchar](100) NULL,
	[periodFrom] [int] NULL,
	[submit] [bit] NULL,
	[ignoreFlag] [bit] NULL,
	[volumeFlag] [bit] NULL,
	[transactionSetup] [nvarchar](100) NULL,
	[freeValueFlag] [bit] NULL,
	[currencyFlag] [bit] NULL,
	[SA_SendStatusId] [int] NOT NULL,
	[SA_SendSourceId] [nvarchar](100) NOT NULL,
	[periodTo] [int] NULL,
 CONSTRAINT [PK_unit4_Send_Forecasts] PRIMARY KEY CLUSTERED 
(
	[SA_SendSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
