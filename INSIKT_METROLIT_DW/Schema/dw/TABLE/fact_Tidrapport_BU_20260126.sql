SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dw].[fact_Tidrapport_BU_20260126](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[PostingDateID] [int] NOT NULL,
	[ProjektID] [int] NOT NULL,
	[AffärsområdeID] [int] NOT NULL,
	[AnställdID] [int] NOT NULL,
	[Timmar] [numeric](28, 8) NULL,
	[Beskrivning] [nvarchar](1024) NULL,
	[RowTypeID] [smallint] NOT NULL,
	[Referensnyckel] [nvarchar](100) NOT NULL
) ON [PRIMARY]

GO
