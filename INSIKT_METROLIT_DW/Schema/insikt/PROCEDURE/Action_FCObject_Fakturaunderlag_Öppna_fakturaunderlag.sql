SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE procedure [insikt].[Action_FCObject_Fakturaunderlag_Öppna_fakturaunderlag] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@ElementKey nvarchar(50),
		@FCVersionID int,
		@UserID int
	)
	as
		
		update f
			set f.IsReadOnly = 0
				,f.Property_Skicka = 0 
				,f.Property_FakturaunderlagstatusID = 1
		from
			insikt.FCObject_Fakturaunderlag f
		where
			f.ID = @ID
			and f.FCProjectID = @ElementKey


		update f
			set f.IsReadOnly = 0 
		from
			insikt.FCObject_fakturaunderlagsrader f
		where
			f.Property_Fakturaunderlag  = @ID
			and f.FCProjectID = @ElementKey


		


GO
