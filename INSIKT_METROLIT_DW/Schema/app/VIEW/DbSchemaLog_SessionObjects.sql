SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [app].[DbSchemaLog_SessionObjects] as
select distinct
	SessionId = s.ID
	,IsActive = s.IsActive
	,LoginName = s.LoginName
	,StartedAt = s.StartedAt
	,Ticket = s.Ticket
	,Description = s.Description
	,ObjectType = l.TargetObjectType
	,ObjectName = quotename(l.SchemaName) + '.' + quotename(l.TargetObjectName)
	,ChangedByLogin = l.LoginName
from
	app.DbSchemaLog_Sessions s
		left join app.DbSchemaLog l on
			l.SessionId = s.ID

GO
