SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create PROCEDURE [insikt].[FCProject_Updating]
	@FCProjectID int
AS
BEGIN

	-- Optimize save project operation in INSIKT by only running the process agent job if the project name have been changed.
	--
	-- Add more properties in the query below if the project dimension have been extended with more data from FCProjectProperty.

 	-- Add UseOldValuesInUpdatedEvent=1 to the select query if the old project property values are needed in the Updated-EV.
 	-- It is useful to identify if any extra job (cube processing or similar) should be run after a project has been saved to database.
	select [Status]=1, [Message]='', UseOldValuesInUpdatedEvent=1
END



GO
