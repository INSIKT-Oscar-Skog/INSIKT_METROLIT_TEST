SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[ProjectDetails](
	[companyId] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_attestant_1_fx] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_attestant_2_fx] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_attestant_3_fx] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_attestant_ac_fx] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_attestant_tid_fx] [nvarchar](20) NOT NULL,
	[customFieldGroups_attestant_last_update_fx] [datetime] NOT NULL,
	[mainProject] [nvarchar](20) NOT NULL,
	[projectId] [nvarchar](20) NOT NULL,
	[projectName] [nvarchar](255) NOT NULL,
 CONSTRAINT [PK_unit4_ProjectDetails] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[projectId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
