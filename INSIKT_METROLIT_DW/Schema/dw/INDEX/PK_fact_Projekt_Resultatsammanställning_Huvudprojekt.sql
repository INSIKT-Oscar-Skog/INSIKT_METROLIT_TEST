ALTER TABLE [dw].[fact_Projekt_Resultatsammanställning_Huvudprojekt] ADD  CONSTRAINT [PK_fact_Projekt_Resultatsammanställning_Huvudprojekt] PRIMARY KEY CLUSTERED 
(
	[FCProjectID] ASC,
	[FCVersionID] ASC,
	[ResultatsammanställningID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
