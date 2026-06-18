SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [insikt].[DTD_Ekonomi_Resultat]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	select ID
	into #DTD
	from [dw].[fact_Resultat] f
		inner join #DrillthroughID dtd ON
					f.[KontoID] = dtd.[Resultatkonto_KontoID]
					--and f.[AvdelningID] = dtd.[Avdelning_AvdelningID]
					and f.[ProjektID] = dtd.[Projekt_ProjektID]
					and f.[GLTransactionTypeID] = dtd.[Transaktionstyp_GLTransactionTypeID]
					and f.[PostingDateID] = dtd.[Datum_DateID]
					and f.[Organisation_LeafID] = dtd.[Organisation_Organisation_LeafID]
		

	select
		[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
			
		,[Konto] = case when [Konto].[KontoID] < 0 then '' else 
		 [Konto].DisplayName end
		
		--,[Avdelning] = case when [Avdelning].[AvdelningID] < 0 then '' else 
		 --[Avdelning].DisplayName end
		
		,[Affärsområde] = case when [Affärsområde].[AffärsområdeID] < 0 then '' else 
		 [Affärsområde].DisplayName end
		,[HuvudProjekt] = case when [HuvudProjekt].[HuvudProjektID] < 0 then '' else 
		 [HuvudProjekt].DisplayName end
		,[Projekt] = case when [Projekt].[ProjektID] < 0 then '' else 
		 [Projekt].DisplayName end
		
		,[Transaktionstyp] = case when [Transaktionstyp].[GLTransactionTypeID] < 0 then '' else 
		 [Transaktionstyp].DisplayName end

		 ,[Motpart] = case when [Motpart].[MotpartID] < 0 then '' else 
		 [Motpart].DisplayName end

		 ,[VerNr] = Cast(f.VerNr as bigint)
		
		,[VerText] =replace(f.Vertext,'&amp;','&')
			
		,[Belopp] = f.[Amount]
		
		,[Antal] = f.[Number]
			from [dw].[fact_Resultat] f
		inner join #DTD dtd on
			f.ID = dtd.ID
							
		inner join [dw].[base_Konto] [Konto] on
			[Konto].[KontoID] = f.[KontoID]
							
		--inner join [dw].[base_Avdelning] [Avdelning] on
		--	[Avdelning].[AvdelningID] = f.[AvdelningID]
							
		inner join [dw].[base_Projekt] [Projekt] on
			[Projekt].[ProjektID] = f.[ProjektID]
		inner join [dw].[base_HuvudProjekt] [HuvudProjekt] on
			[HuvudProjekt].[HuvudProjektID] = [Projekt].[HuvudProjektID]
		inner join [dw].[base_Affärsområde] [Affärsområde] on
			[Affärsområde].[AffärsområdeID] = [f].[AffärsområdeID]
							
		inner join [dw].[base_GLTransactionType] [Transaktionstyp] on
			[Transaktionstyp].[GLTransactionTypeID] = f.[GLTransactionTypeID]

		inner join [dw].[base_Motpart] [Motpart] on
			[Motpart].[MotpartID] = [f].[MotpartID]
								
		inner join [dw].[dim_Time] Datum on
			[Datum].[DateID] = f.[PostingDateID]
			

GO
