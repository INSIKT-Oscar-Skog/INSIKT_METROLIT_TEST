SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DataSourceDimensionAttribute](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[DataSourceDimensionID] [int] NOT NULL,
	[Name] [nvarchar](150) NOT NULL,
	[Caption] [nvarchar](150) NOT NULL,
 CONSTRAINT [PK_DataSourceDimensionAttribute] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
ALTER TABLE [dbo].[DataSourceDimensionAttribute]  WITH CHECK ADD  CONSTRAINT [FK_DataSourceDimensionAttribute_DataSourceDimension] FOREIGN KEY([DataSourceDimensionID])
REFERENCES [dbo].[DataSourceDimension] ([ID])
GO
ALTER TABLE [dbo].[DataSourceDimensionAttribute] CHECK CONSTRAINT [FK_DataSourceDimensionAttribute_DataSourceDimension]
GO
