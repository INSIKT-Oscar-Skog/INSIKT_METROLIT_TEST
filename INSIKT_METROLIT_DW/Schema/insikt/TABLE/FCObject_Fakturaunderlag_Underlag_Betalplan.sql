SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsReadOnly] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Namn] [nvarchar](1000) NULL,
	[Belopp] [decimal](28, 8) NULL,
	[InnehålletBelopp] [decimal](28, 8) NULL,
	[FaktureratBelopp] [decimal](28, 8) NULL,
	[Datum] [date] NULL,
	[FakturaunderlagstatusID] [int] NULL,
	[Klar] [bit] NULL,
	[BetalplanReferensID] [nvarchar](1000) NULL,
	[PrestationsbundenID] [nvarchar](1000) NULL,
	[MonthID] [int] NULL,
	[Property_Insikt_fakturaunderlag_nr] [nvarchar](50) NULL,
 CONSTRAINT [PK_FCObject_Fakturaunderlag_Underlag_Betalplan] PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
CREATE CLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Betalplan_ClusteredIndex] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan]
(
	[FCProjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Betalplan_FCObjectID] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan]
(
	[FCObjectID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [IX_FCObject_Fakturaunderlag_Underlag_Betalplan_FCObjectID_Unique] ON [insikt].[FCObject_Fakturaunderlag_Underlag_Betalplan]
(
	[FCObjectID] ASC
)
WHERE ([FCObjectID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
