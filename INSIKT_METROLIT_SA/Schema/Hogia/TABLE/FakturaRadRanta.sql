SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [Hogia].[FakturaRadRanta](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[FakturaradId] [int] NOT NULL,
	[FakturaNrRanta] [money] NOT NULL,
	[FakturaDatum] [datetime] NOT NULL,
	[BetalDatum] [datetime] NOT NULL,
	[AntalRanteDagar] [int] NOT NULL,
	[FakturaBelopp] [money] NOT NULL
) ON [PRIMARY]

GO
