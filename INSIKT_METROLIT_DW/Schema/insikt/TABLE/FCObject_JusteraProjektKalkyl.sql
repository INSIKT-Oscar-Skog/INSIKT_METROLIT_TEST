SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [insikt].[FCObject_JusteraProjektKalkyl](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FCObjectID] [int] NULL,
	[FCProjectID] [int] NOT NULL,
	[FCVersionID] [int] NULL,
	[CreatedByUserID] [int] NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[ModifiedByUserID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[IsExternal] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[Property_Kapitel] [nvarchar](1000) NULL,
	[Property_Kalkylpost] [nvarchar](1000) NULL,
	[Property_Identitet] [nvarchar](1000) NULL,
	[Property_Sorteringssiffra] [nvarchar](1000) NULL,
	[Property_ArtikelNr] [nvarchar](1000) NULL,
	[Property_Benämning] [nvarchar](1000) NULL,
	[Property_Mängd] [decimal](28, 8) NULL,
	[Property_Enhet] [nvarchar](1000) NULL,
	[Property_Material] [decimal](28, 8) NULL,
	[Property_Grossist] [nvarchar](1000) NULL,
	[Property_Tid] [decimal](28, 8) NULL,
	[Property_UE] [decimal](28, 8) NULL,
	[Property_Rabatt] [decimal](28, 8) NULL,
	[Property_Spill] [decimal](28, 8) NULL,
	[Property_Yrke] [nvarchar](1000) NULL,
	[Property_Konto] [nvarchar](1000) NULL,
	[Property_PE_Konto] [nvarchar](1000) NULL,
	[Property_P2_Konto] [nvarchar](1000) NULL,
	[Property_Vikt] [decimal](28, 8) NULL,
	[Property_Viktklass] [nvarchar](1000) NULL,
	[Property_kg_CO2e] [decimal](28, 8) NULL,
	[Property_CO2klass] [nvarchar](1000) NULL,
	[Property_Kontomappning] [int] NULL,
	[Property_Just_Mängd] [decimal](28, 8) NULL,
	[Property_Totaltid] [decimal](28, 8) NULL,
	[Property_Arbetskostnad] [decimal](28, 8) NULL,
	[Property_Materialkostnad] [decimal](28, 8) NULL,
	[Property_UE_kostnad] [decimal](28, 8) NULL,
	[Property_Summa] [decimal](28, 8) NULL,
	[Property_Aktivitet] [nvarchar](1000) NULL,
	[Property_Kategori] [nvarchar](1000) NULL,
	[Property_Skapad] [date] NULL,
	[Property_Uppdaterad] [date] NULL,
	[Property_Notering] [nvarchar](1000) NULL,
	[Property_Konto_Delning] [bit] NULL,
	[Property_Övrigt] [decimal](28, 8) NULL,
 CONSTRAINT [PK_FCObject_JusteraProjektKalkyl] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
