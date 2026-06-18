SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [unit4].[CustomersRotDetails](
	[companyId] [nvarchar](20) NOT NULL,
	[customerId] [nvarchar](20) NOT NULL,
	[customFieldGroups_rot_andel_1_fx] [int] NULL,
	[customFieldGroups_rot_andel_2_fx] [int] NULL,
	[customFieldGroups_rot_andel_3_fx] [int] NULL,
	[customFieldGroups_rot_brf_orgnr_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot_fastighetsbeteckning_fx] [nvarchar](100) NULL,
	[customFieldGroups_rot_flatnr_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot_personnr_1_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot_personnr_2_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot_personnr_3_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot2_brf_orgnr_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot2_flatnr_fx] [nvarchar](30) NULL,
	[customFieldGroups_rot3_fastighetsbeteckning_fx] [nvarchar](100) NULL,
 CONSTRAINT [PK_unit4_CustomersRotDetails] PRIMARY KEY CLUSTERED 
(
	[companyId] ASC,
	[customerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
