SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


 
CREATE procedure [dbo].[Support_SearchAllProceduresAndViews]
(
	@SearchStr nvarchar(100)
	,@SearchDatabase nvarchar(100) = null
)
as
declare @SearchStr2 nvarchar(100)
 
set @SearchStr2 = QUOTENAME('%' + @SearchStr + '%','''')
 
if @SearchDatabase is null
begin
	set @SearchDatabase = DB_NAME()
end
 
declare @DynSQL nvarchar(MAX)
 
set @DynSQL =
	'
	select
	p.object_id
	,type
	,name
	from
	' + ISNULL(@SearchDatabase + '.', '') + 'sys.sql_modules m
	inner join ' + ISNULL(@SearchDatabase + '.', '') + 'sys.objects p on
	p.object_id = m.object_id
	where p.type in (''P'', ''V'') and definition like ' + @SearchStr2 + '
	'
 
create table #objects
(
	[object_id] int
	,[type] nvarchar(max)
	,[name] nvarchar(max)
)
 
insert into #objects
exec (@DynSQL)
 
if @@ROWCOUNT > 0
begin
 
	select
		[Object type] = IIF(type = 'V', 'View', 'Procedure')
		,[Object name] = [name]
	from #objects
	order by [name]
end
else
begin
	select @SearchStr + ' was not find in any procedure in database: ' + @SearchDatabase
end
 

GO
