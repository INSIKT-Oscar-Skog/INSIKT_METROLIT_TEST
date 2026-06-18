SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [insikt].[DTD_Ekonomi_Balans]
(
	@measureUniqueName varchar(200),
	@userID int
)
as
	select ID
	into #DTD
	from [dw].[fact_Balans] f
		inner join #DrillthroughID dtd ON
			--f.[BolagID] = dtd.[Bolag_BolagID] and
			f.[GLTransactionTypeID] = dtd.[Transaktionstyp_GLTransactionTypeID] and
			f.[KontoID] = dtd.[Balanskonto_KontoID] and
			f.[Organisation_LeafID] = dtd.[Organisation_Organisation_LeafID] and
			f.[PostingDateID] = dtd.[Datum_DateID] and
			f.[ProjektID] = dtd.[Projekt_ProjektID]
		

	select
			[Datum] = case when [Datum].[DateID] = 0 then '' else [Datum].DateName end
			
		,[Konto] = case when [Konto].[KontoID] < 0 then '' else 
		 [Konto].DisplayName end
		
		--,[Bolag] = case when [Bolag].[BolagID] < 0 then '' else 
		-- [Bolag].DisplayName end
		,[Huvudprojekt] = case when [HuvudProjekt].[HuvudProjektID] < 0 then '' else 
		 [HuvudProjekt].DisplayName end
		,[Projekt] = case when [Projekt].[ProjektID] < 0 then '' else 
		 [Projekt].DisplayName end

		 --,[Motpart] =case when [Motpart].[MotpartID] < 0 then '' else 
		 --[Motpart].DisplayName end
		
		,[Transaktionstyp] = case when [Transaktionstyp].[GLTransactionTypeID] < 0 then '' else 
		 [Transaktionstyp].DisplayName end

		 ,[VerNr] = Cast(f.VerNr as bigint)
		
		,[VerText] =replace(f.Vertext,'&amp;','&')
		 
			
		,[Belopp] = f.[Amount]
		
		
		
		,[Antal] = f.[Number]
			from [dw].[fact_Balans] f
		inner join #DTD dtd on
			f.ID = dtd.ID
							
		inner join [dw].[base_Konto] [Konto] on
			[Konto].[KontoID] = f.[KontoID]
							
		--inner join [dw].[base_Bolag] [Bolag] on
			--[Bolag].[BolagID] = f.[BolagID]
							
		inner join [dw].[base_Projekt] [Projekt] on
			[Projekt].[ProjektID] = f.[ProjektID]
		inner join [dw].[base_HuvudProjekt] [HuvudProjekt] on
			[HuvudProjekt].[HuvudProjektID] = [Projekt].[HuvudProjektID]

							
		inner join [dw].[base_GLTransactionType] [Transaktionstyp] on
			[Transaktionstyp].[GLTransactionTypeID] = f.[GLTransactionTypeID]
								
		inner join [dw].[dim_Time] Datum on
			[Datum].[DateID] = f.[PostingDateID]
									
		where f.RowTypeID <> 11
	

GO
