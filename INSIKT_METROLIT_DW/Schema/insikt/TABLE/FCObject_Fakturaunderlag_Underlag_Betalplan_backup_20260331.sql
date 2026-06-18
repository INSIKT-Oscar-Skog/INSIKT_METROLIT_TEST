SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan_backup_20260331](
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[Property_Nr] [int] NULL,
	[Property_Lyft] [nvarchar](1000) NULL,
	[Property_Belopp] [decimal](28, 8) NULL,
	[Property_Innehållet_belopp] [decimal](28, 8) NULL,
	[Property_Fakturerat_belopp] [decimal](28, 8) NULL,
	[Property_FakturaunderlagstatusID] [int] NULL,
	[Property_Klar] [bit] NULL,
	[Property_Is_Tidsbunden] [bit] NULL,
	[Property_Is_Prestationsbunden] [bit] NULL,
	[Property_Lyft_MonthID] [int] NULL,
	[Property_DatumID] [date] NULL
) ON [PRIMARY]

GO
