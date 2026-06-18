SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create procedure unit4.[Send_Batch_Checkout]
(
	@SendTable nvarchar(256)
	,@SendContentQuery nvarchar(max)
	,@BatchSize int = null
	,@GroupBy nvarchar(max) = null
	,@Filter nvarchar(max) = null
)
as
begin try
	select
		name = Item
		,colPos = ListPos
	into #GroupBy
	from 
		unit4.SplitObjectList(@GroupBy)


	DECLARE @SendLogTable nvarchar(512) = quotename(parsename(isnull(@SendTable, 'dbo'), 2)) + '.' + quotename(parsename(@SendTable, 1) + '_log');


	IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = parsename(@SendLogTable, 1) AND schema_name(schema_id) = parsename(@SendLogTable, 2))
	BEGIN
		DECLARE @SchemaName nvarchar(128) = parsename(@SendLogTable, 2);
		DECLARE @SQL nvarchar(max) = @SchemaName + '.Send_CreateLogTable ''' + @SendTable + '''';
		EXEC sp_executesql @SQL;
	END;

	
	if @BatchSize = 0 set @BatchSize = null;
	select
		col.name
		,PkOrder = pkCol.key_ordinal
	into #primary_key_columns
	from
		sys.indexes pk
			inner join sys.index_columns pkCol on
				pkCol.index_id = pk.index_id
				and pkCol.object_id = pk.object_id
			inner join sys.columns col on
				col.object_id = pk.object_id
				and col.column_id = pkCol.column_id
	where
		pk.object_id = object_id(@SendTable)
		and pk.is_primary_key = 1;
	if @@ROWCOUNT = 0
		raiserror('Send table %s either does not exist or does not have a primary key.', 16, 10, @SendTable);

	if not exists(select 1 from sys.columns where object_id = object_id(@SendTable) and name = 'SA_SendStatusID')
		raiserror('Send table %s is missing column SA_SendStatusID.', 16, 10, @SendTable);

	declare @PrimaryKeyColumnList nvarchar(max) = null;
	select @PrimaryKeyColumnList = isnull(@PrimaryKeyColumnList + N',', N'') + quotename(name) from #primary_key_columns order by PkOrder;


	declare @GroupByColumnList nvarchar(max) = null;
	select @GroupByColumnList = isnull(@GroupByColumnList + N',', N'') + quotename(name) from #GroupBy order by colPos
	

	declare @MissingQueueMessage nvarchar(max) = N'';
	with MandatoryColumns as
	(
		select * From 
		(values
			('SA_SendID'), ('SA_CreatedDate'),('SA_BatchID'), ('SA_SendDate'),('SA_SendStatusID'),('SA_ErrorMessage'), ('SA_SendContent')
		) v(name)
		union select 
			name
		from
			#primary_key_columns
	)	
	select 
		@MissingQueueMessage = @MissingQueueMessage + IIF(c.name is null, N', ' + mc.name, N'')
	from
		sys.objects t
			cross join MandatoryColumns mc
			left join sys.columns c on
				c.object_id = t.object_id
				and c.name = mc.name
	where
		t.object_id = object_id(@SendLogTable);
	if @@rowcount = 0 
		raiserror('Send log table table %s is missing', 16, 10, @SendLogTable);

	if LEN(@MissingQueueMessage) > 0
		begin
			set @MissingQueueMessage = stuff(@MissingQueueMessage, 1,2,N'');
			raiserror('The following columns of send log table %s are missing: %s', 16, 10, @SendLogTable, @MissingQueueMessage);
		end

	declare @DynSql nvarchar(max);
	set @DynSql = N'
		begin tran;

		update ' + @SendLogTable + ' set
			SA_SendStatusID = -10
			,SA_ErrorMessage = ''Queued for sending but not not sent before next batch was created.'' 
			,SA_SendDate = GETUTCDATE()
		where
			SA_SendStatusID = 1
			' + isnull(N'and ' + @Filter, N'') + N';


		declare @LogToSend table
		(
			SA_SendID int not null primary key
			,SA_BatchID int not null
		)
		insert into ' + @SendLogTable + N'
		(
			SA_BatchID
			,SA_SendStatusID
			,SA_SendContent
			,' + @PrimaryKeyColumnList + N'
		)
		output inserted.SA_SendID, inserted.SA_BatchID into @LogToSend
		select 
			SA_BatchID = 
				isnull(cast(IdentityProperty(OBJECT_ID(''' + @SendLogTable + N'''), ''LastValue'') as int), 0)' 
				+ 
				IIF
				(
					@GroupByColumnList <> N''
					,N'
				+ (RANK() over (order by ' + @GroupByColumnList + N') - 1)'
					,N''
				)
				+
				IIF
				(
					@BatchSize is null
					,N''
					,N'
				+ 
				(
					ROW_NUMBER() over
					(' 
					+
					iif
					(
						@GroupByColumnList <> N''
						,N'
						partition by
							' + @GroupByColumnList 
						,N''
					)
					+
					+ N'				
						order by
							' + @PrimaryKeyColumnList + N'
					) - 1
				) / ' + cast(isnull(@BatchSize, 1) as nvarchar(max))
				) + N'
				+ 1
			,SA_SendStatusID = 1
			,SA_SendContent = 
				(
		' +			@SendContentQuery +N'
				)
			,' + @PrimaryKeyColumnList + '
		from
			' + @SendTable + N'
		where
			SA_SendStatusID <> 100
			' + isnull(N'and ' + @Filter, N'') + N';


		update sendTab set
			SA_SendStatusID = 1
		from
			@LogToSend logToSend
				inner join ' + @SendLogTable + N' logTab on
					logTab.SA_SendID = logToSend.SA_SendID
				inner join ' + @SendTable + N' sendTab on
					' +
					(
						select
							iif(PkOrder > 1, N' and ', N'') + N'sendTab.' +  quotename(name) + N' = logTab.' +  quotename(name)
						from
							#primary_key_columns
						order by
							PkOrder
						for xml path(''), type
					).value(N'.', N'nvarchar(max)') + N'
		where
			sendTab.SA_SendStatusID not in (1, 100);
		'
		+
		IIF
		(
			@GroupByColumnList <> ''
			,N'
		select distinct 
			SA_BatchID = logToSend.SA_BatchID
			,' + @GroupByColumnList + N'
		from 
			@LogToSend logToSend
				inner join ' + @SendLogTable + N' logTab on
					logTab.SA_SendID = logToSend.SA_SendID
		order by
			logToSend.SA_BatchID
			,' + @GroupByColumnList
			,
			N'
		select distinct 
			SA_BatchID = logToSend.SA_BatchID	
		from 
			@LogToSend logToSend	
		order by
			logToSend.SA_BatchID'
		)
		+
		N'

		delete from ' + @SendLogTable + N' where SA_CreatedDate < cast(dateadd(month, -12, getutcdate()) as date)
			
		commit tran;
		'

print @DynSQL;
	exec (@DynSQL);
end try
begin catch
	throw;
end catch

GO
