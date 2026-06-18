SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[Send_SalesOrders_Attatchment_log](
	[SA_SendID] [int] IDENTITY(1,1) NOT NULL,
	[SA_CreatedDate] [datetime] NOT NULL,
	[SA_BatchID] [int] NOT NULL,
	[SA_SendDate] [datetime] NULL,
	[SA_SendStatusID] [int] NOT NULL,
	[SA_ErrorMessage] [nvarchar](1024) NULL,
	[SA_SendContent] [nvarchar](max) NULL,
	[companyId] [nvarchar](20) NOT NULL,
	[SA_SendSourceId] [nvarchar](50) NOT NULL,
	[fileName] [nvarchar](512) NOT NULL,
 CONSTRAINT [PK_unit4_Send_SalesOrders_Attatchment_log] PRIMARY KEY CLUSTERED 
(
	[SA_SendID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_unit4_Send_SalesOrders_Attatchment_log_BatchID_refPk] ON [unit4].[Send_SalesOrders_Attatchment_log]
(
	[SA_BatchID] ASC,
	[companyId] ASC,
	[SA_SendSourceId] ASC,
	[fileName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_unit4_Send_SalesOrders_Attatchment_log_SA_CreatedDate] ON [unit4].[Send_SalesOrders_Attatchment_log]
(
	[SA_CreatedDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [unit4].[Send_SalesOrders_Attatchment_log] ADD  CONSTRAINT [IX_unit4_Send_SalesOrders_Attatchment_log_CreatedDate]  DEFAULT (getutcdate()) FOR [SA_CreatedDate]
GO
ALTER TABLE [unit4].[Send_SalesOrders_Attatchment_log] ADD  CONSTRAINT [IX_unit4_Send_SalesOrders_Attatchment_log_SA_SendStatusID]  DEFAULT ((0)) FOR [SA_SendStatusID]
GO
