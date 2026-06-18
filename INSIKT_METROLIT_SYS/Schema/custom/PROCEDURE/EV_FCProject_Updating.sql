SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [custom].[EV_FCProject_Updating]
	@ProjectID int
AS
BEGIN
	-- Optimize save project operation in INSIKT by only running the process agent job if the project name have been changed.
	--
	-- Add more properties in the query below if the project dimension have been extended with more data from FCProjectProperty.



	declare @runJobs bit = 0
	declare @namePropertyID int = (select ID from FCProjectProperty where Name = 'Projektnamn' and FCTypeID = 2)
	if exists (select 1 from #projectPropertyValues where FCProjectPropertyID IN (@namePropertyID) and HasChanged = 1)
		set @runJobs = 1

 	-- Add UseOldValuesInUpdatedEvent=1 to the select query if the old project property values are needed in the Updated-EV.
 	-- It is useful to identify if any extra job (cube processing or similar) should be run after a project has been saved to database.
	select [Status]=1, [Message]='', [RunJobs]=@runJobs
END

GO
