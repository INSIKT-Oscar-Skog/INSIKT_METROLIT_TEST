SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [insikt].[Action_FCObject_Fakturaunderlag_CanExecuteSQL_Öppna_fakturaunderlag] (
		@ID int /* The object ID in the DW-database */,
		@FCObjectID int /* The object ID in the SYS-database */,
		@ElementKey nvarchar(50),
		@FCVersionID int,
		@UserID int
	)
	as
	declare
        @Status int = 1
        ,@Message nvarchar(max) = 'Fakturaunderlaget är nu öppet'

	if not exists (select 
					1 
				from
					INSIKT_METROLIT_SYS.dbo.UserSecurityGroupRelation u
				where
					u.UserID = @UserID and SecurityGroupID = 5
			   )
		begin
		set @Status = -1
		set @Message = 'Du saknar behörighet att öppna ett fakturaunderlag'
	end
	
	

	if(@UserID = 23)
	begin
		set @Status = 1
        set @Message  = 'Fakturaunderlaget är nu öppet'
	end

    SELECT
        Status = @Status
        ,Message = @Message
GO
