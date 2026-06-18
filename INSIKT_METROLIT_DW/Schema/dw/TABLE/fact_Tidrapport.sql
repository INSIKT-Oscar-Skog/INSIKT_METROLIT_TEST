SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Tidrapport](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[PostingDateID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[AffärsområdeID] [int] NOT NULL,
	[AnställdID] [int] NOT NULL,
	[Timmar] [numeric](28, 8) NULL,
	[Beskrivning] [nvarchar](1024) NULL,
	[Löneart] [nvarchar](250) NULL,
	[RowTypeID] [smallint] NOT NULL,
	[Referensnyckel] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK__fact_Tid__3214EC274AC2B0CB] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
