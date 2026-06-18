SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create procedure unit4.[Send_CreateLogTable]
(
	@SendTable nvarchar(512)
)
as
declare @SendLogTable nvarchar(512) = quotename(parsename(isnull(@SendTable, 'dbo'), 2)) + '.' + quotename(parsename(@SendTable, 1) + '_log');

declare @DynSQL nvarchar(max);

with LogTableColumns as
(	
	select
		ColumnIndex = c.column_id
		,ColumnName = c.Name
		,DataTypeDefinition = 
			dt.name + 
				case
					when dt.name in ('varbinary', 'varchar', 'nvarchar') and c.max_length = -1 then N'(max)'
					when dt.name like 'n%char' then N'(' + cast(c.max_length / 2 as nvarchar(12)) + N')'
					when dt.name like '%char' then N'(' + cast(c.max_length as nvarchar(12)) + N')'
					when dt.name like ('%binary') then N'(' + cast(c.max_length as nvarchar(12)) + N')'
					when dt.name in ('datetime2', 'datetimeoffset', 'time') then iif(c.scale = 7, N'', N'(' + cast(c.scale as nvarchar(12)) + N')')
					when dt.name in ('numeric', 'decimal') then N'(' + cast(c.precision as nvarchar(12)) + N',' + cast(c.scale as nvarchar(12))+ N')'
					when dt.name in ('float') then iif(c.precision = 53, N'', N'(' + cast(c.precision as nvarchar(12)) + N')')
					else N''
				end
				+
				iif(c.is_nullable = 1, ' null', ' not null')
		,PrimaryKeyColumn = pkCol.index_column_id
	from
		sys.objects o
			inner join sys.columns c on
				c.object_id = o.object_id
			inner join sys.types dt on
				dt.user_type_id = c.user_type_id
			inner join sys.indexes pkIx on
				pkIx.object_id = o.object_id
				and pkIx.is_primary_key = 1
			inner join sys.index_columns pkCol on
				pkCol.object_id = o.object_id
				and pkCol.index_id = pkIx.index_id
				and pkCol.column_id = c.column_id
	where
		o.object_id = object_id(@SendTable)
		and c.name not in 
		(
			 'SA_SendID'
			,'SA_CreatedDate'
			,'SA_BatchID'
			,'SA_SendDate'
			,'SA_SendStatusID'
			,'SA_ErrorMessage'
		)
)
select
	@DynSQL =	N'
create table ' + @SendLogTable + N'
(
	[SA_SendID] [int] IDENTITY(1,1) NOT NULL,
	[SA_CreatedDate] [datetime] NOT NULL CONSTRAINT ' + quotename(N'IX_' +isnull(PARSENAME(@SendLogTable, 2), 'dbo') +  N'_' + PARSENAME(@SendLogTable, 1) + N'_CreatedDate') + N' DEFAULT getutcdate(),
	[SA_BatchID] [int] NOT NULL,
	[SA_SendDate] [datetime] NULL,
	[SA_SendStatusID] [int] NOT NULL CONSTRAINT ' + quotename(N'IX_' +isnull(PARSENAME(@SendLogTable, 2), 'dbo') +  N'_' + PARSENAME(@SendLogTable, 1) + N'_SA_SendStatusID') + N' DEFAULT 0,
	[SA_ErrorMessage] [nvarchar](1024) NULL,
	[SA_SendContent] [NVARCHAR](MAX) NULL'
	+
	(
		select N',
	' +	QUOTENAME(c.ColumnName) + N' ' + c.DataTypeDefinition
		from
			LogTableColumns c
		order by
			c.ColumnIndex
		for xml path(''), type
	).value(N'.', 'nvarchar(max)')
	+
	N'
	,
	CONSTRAINT ' + quotename(N'PK_' +isnull(PARSENAME(@SendLogTable, 2), 'dbo') +  N'_' + PARSENAME(@SendLogTable, 1)) + N' PRIMARY KEY CLUSTERED 
	(
		[SA_SendID] ASC

	)
);

create index ' + quotename(N'IX_' +isnull(PARSENAME(@SendLogTable, 2), 'dbo') +  N'_' + PARSENAME(@SendLogTable, 1) + N'_BatchID_refPk') + N' on ' + @SendLogTable + N'
(
	[SA_BatchID]'
	+
	(

		select N',
	' +	QUOTENAME(c.ColumnName)
		from
			LogTableColumns c
		where
			PrimaryKeyColumn is not null
		order by
			c.PrimaryKeyColumn
		for xml path(''), type
	).value(N'.', 'nvarchar(max)')
	+
	N'
);


create index ' + quotename(N'IX_' +isnull(PARSENAME(@SendLogTable, 2), 'dbo') +  N'_' + PARSENAME(@SendLogTable, 1) + N'_SA_CreatedDate') + N' on ' + @SendLogTable + N'
(
	[SA_CreatedDate]
);
';



if @DynSQL is null
	raiserror('Unable to create send log table %s for table %s. Make sure %s exists and have a primary key.', 16, 10, @SendLogTable, @SendTable, @SendTable);

begin try
	exec (@DynSQL);
end try
begin catch
	raiserror ('%s', 10, 10, @DynSQL);
	throw;
end catch

GO
