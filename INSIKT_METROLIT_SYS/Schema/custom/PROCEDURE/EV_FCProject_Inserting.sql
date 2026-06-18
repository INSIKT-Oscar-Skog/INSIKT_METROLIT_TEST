SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [custom].[EV_FCProject_Inserting]
	@ProjectID int
AS
BEGIN

	SELECT 1 as Status, '' as Message
END

GO
