SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[base_Leverantörfaktura_20261102](
	[LeverantörfakturaID] [int] IDENTITY(1,1) NOT NULL,
	[LeverantörID] [int] NOT NULL,
	[Code] [nvarchar](50) NULL,
	[Name] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[Fakturadatum] [int] NULL,
	[Förfallodatum] [int] NULL,
	[FakturastatusID] [int] NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedBy] [nvarchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[IsDeleted] [bit] NOT NULL
) ON [PRIMARY]

GO
