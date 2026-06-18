SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [insikt].[Action_FCObject_JusteraProjektKalkyl_CanExecuteSQL] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@Elementkey int,
		@FCVersionID int,
		@UserID int
	)
	as


	declare
        @Status int = 1
        ,@Message nvarchar(max) = 'OK'

	-- Validering för att kolla så att vi inte står på "välj konto" på raden. bc\triandori
	if not exists (
				select 1
				from #ObjectPropertyValues
				where 
					FCObjectPropertyID = 70
					and ValueNumeric is not null
	)
	begin
		set @Status = -1
		set @Message = 'Rad saknar konto'
	end
	
	
    SELECT
        Status = @Status
        ,Message = @Message
		

GO
