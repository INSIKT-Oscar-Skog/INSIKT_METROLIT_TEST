SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ==========================================================================================
-- Author:		TRIMMA Affärsutveckling AB
-- Description:	Add null members
---------------------------------------------------------------------------------------------
-- OBS!
-- DO NOT CALL THIS PROCEDURE!
-- Set the flag AddNullMembers of the table app.DimensionPartType to add null members. This 
-- procedure will then be called every time SyncDimensionPart is executed.
-- ==========================================================================================
CREATE procedure [app].[AddNullDimensionPartMembers_UpdateSingleKeyRelatedNullMemberID]
(
	@ParentDimensionPartTypeID int
	,@Debug bit = 0
) as

set nocount on;

declare @ProcName sysname, @TranCount int
set @ProcName = coalesce(object_name(@@procid), 'No procedure name available')
set @TranCount = @@TRANCOUNT

-- SET XACT_ABORT ON will cause the transaction to be uncommittable
-- when the constraint violation occurs and other runtime errors occure. 
set xact_abort on;
set nocount on

declare @NewLine nchar(2)
set @NewLine = nchar(13) + nchar(10)

if @Debug is null set @Debug = 0

begin try
	declare 
		@DimensionPartName nvarchar(max)
		,@DimensionPartIDColumnName nvarchar(max)
		,@DimensionPartTableName  nvarchar(max)
		,@DimensionPartKeyTypeID int
		,@DynSQL nvarchar(max)
	select
		@DimensionPartName = Name
		,@DimensionPartIDColumnName = IDColumnName
		,@DimensionPartTableName = TableName
		,@DimensionPartKeyTypeID = DimensionPartKeyTypeID
	from
		app.DimensionPartType t
	where
		t.DimensionPartTypeID = @ParentDimensionPartTypeID
	if @@rowcount = 0
		raiserror('No DimensionPartType with ID %i exists.', 16, 10, @ParentDimensionPartTypeID)

	if @DimensionPartKeyTypeID <> 1
		raiserror('DimensionPartType with ID = %i has a DimensionPartKeyTypeID <> 1', 16, 10, @ParentDimensionPartTypeID)

	if not exists(select 1 from sys.columns where object_id = object_id(@DimensionPartTableName) and name = 'KeyRelatedNullMemberID')
		begin
			-- Add KeyRelatedNullMemberID to base table.
			set @DynSQL = N'alter table ' + @DimensionPartTableName + N'  add KeyRelatedNullMemberID int;'
			print '-- Adding column [KeyRelatedNullMemberID] to ' + @DimensionPartTableName
			if (@Debug <> 0)
				exec app.PrintMax @DynSQL
			else
				exec (@DynSQL);
			
			set @DynSQL = N'create nonclustered index ' + quotename(N'IX_' + PARSENAME(@DimensionPartTableName, 1) +  N'_KeyRelatedNullMemberID')
				+ N' on ' + @DimensionPartTableName + N' (KeyRelatedNullMemberID);'
			
			if (@Debug <> 0)
				exec app.PrintMax @DynSQL
			else
				exec (@DynSQL);
		end

	set @DynSQL = N'
		with MissingNull as
		(
			select
				m.' + @DimensionPartIDColumnName + N'
				,KeyRelatedNullMemberID = (select ISNULL(min(KeyRelatedNullMemberID), 0) from ' + @DimensionPartTableName + N') - ROW_NUMBER() over (order by m.' + @DimensionPartIDColumnName + N')
			from
				' + @DimensionPartTableName + N' m
			where
				m.KeyRelatedNullMemberID is null
		)
		update d set
			KeyRelatedNullMemberID = m.KeyRelatedNullMemberID
		from
			' + @DimensionPartTableName + N' d
				inner join MissingNull m on
					m.' + @DimensionPartIDColumnName + N' = d.' + @DimensionPartIDColumnName + N''

	if (@Debug <> 0)
		exec app.PrintMax @DynSQL
	else
		exec (@DynSQL);

end try
begin catch
	--
	-- Rollback transactions
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.ReThrowError
end catch

GO
