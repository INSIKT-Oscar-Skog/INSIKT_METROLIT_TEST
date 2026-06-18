SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



create PROCEDURE [insikt].[FCProject_Inserting]
	@FCProjectID int
AS
BEGIN

	SELECT 1 as Status, '' as Message, UseOldValuesInUpdatedEvent=1
END



GO
