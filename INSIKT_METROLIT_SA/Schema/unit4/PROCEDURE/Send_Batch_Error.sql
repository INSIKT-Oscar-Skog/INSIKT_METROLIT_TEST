SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create procedure unit4.[Send_Batch_Error]
(
	@SendTable nvarchar(256)
	,@SA_BatchID int
	,@SA_ErrorMessage nvarchar(1024) = null
) as
begin try
	declare @SendLogTable nvarchar(512) = quotename(parsename(isnull(@SendTable, 'dbo'), 2)) + '.' + quotename(parsename(@SendTable, 1) + '_log');
	if @SA_ErrorMessage is null set @SA_ErrorMessage = 'Error sending, see IntegrationLog for more information.'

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

	declare 
		@DynSql nvarchar(max)
		,@DynSqlParam nvarchar(max);
	
	set @DynSql = N'
		begin tran;
		update logTab set
			SA_SendStatusID = -100
			,SA_ErrorMessage = @SA_ErrorMessage
			,SA_SendDate = getutcdate()
		from
			' + @SendLogTable + N' logTab
		where	
			logTab.SA_BatchID = @SA_BatchID;

		update sendTab set
			SA_SendStatusID = -100
		from
			' + @SendLogTable + N' logTab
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
					) .value(N'.', N'nvarchar(max)') + N'
		where
			logTab.SA_SendStatusID = -100
			and logTab.SA_BatchID = @SA_BatchID
			and sendTab.SA_SendStatusID = 1;

		commit tran;
			';
			set @DynSqlParam = N'@SA_BatchID int, @SA_ErrorMessage nvarchar(1024)';
			print @DynSql;
			exec sp_executesql @DynSql, @DynSqlParam, @SA_BatchID, @SA_ErrorMessage;

end try
begin catch
	throw;
end catch


GO
