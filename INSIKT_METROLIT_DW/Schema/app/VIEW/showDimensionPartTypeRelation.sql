SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [app].[showDimensionPartTypeRelation] as
select distinct
	DimensionPartTypeID = dp.DimensionPartTypeID
	,ParentDimensionPartTypeID = parentDp.DimensionPartTypeID
	,RelationTypeID =
		case
			when
				-- Kompositnycklad dimensionsdel:
				-- relationen är KEY om alla FK-kolumner ingår i childens PK
				dp.DimensionPartKeyTypeID = 2
				and not exists
				(
					select
						1
					from
						sys.foreign_key_columns fkCol
							left join sys.indexes tabPKIx on
								tabPKIx.is_primary_key = 1
								and tabPKIx.object_id = fkCol.parent_object_id
							left join sys.index_columns tabPKIxCol on
								tabPKIxCol.object_id = tabPKIx.object_id
								and tabPKIxCol.index_id = tabPKIx.index_id
								and tabPKIxCol.column_id = fkCol.parent_column_id
					where
						fkCol.constraint_object_id = fk.object_id
						and tabPKIxCol.column_id is null
				)
			then
				'KEY'

			when
				-- Singelnycklad dimensionsdel:
				-- relationen är KEY endast om det finns ett unikt index
				-- som innehåller Code + samtliga FK-kolumner för just denna relation
				dp.DimensionPartKeyTypeID = 1
				and exists
				(
					select
						1
					from
						sys.indexes dpIx
					where
						dpIx.object_id = dpObj.object_id
						and dpIx.is_unique = 1
						and exists
						(
							select
								1
							from
								sys.columns codeCol
									inner join sys.index_columns codeIxCol on
										codeIxCol.object_id = codeCol.object_id
										and codeIxCol.column_id = codeCol.column_id
										and codeIxCol.index_id = dpIx.index_id
										and codeIxCol.is_included_column = 0
							where
								codeCol.object_id = dpObj.object_id
								and codeCol.name = 'Code'
						)
						and not exists
						(
							select
								1
							from
								sys.foreign_key_columns fkCol
									left join sys.index_columns fkIxCol on
										fkIxCol.object_id = dpIx.object_id
										and fkIxCol.index_id = dpIx.index_id
										and fkIxCol.column_id = fkCol.parent_column_id
										and fkIxCol.is_included_column = 0
							where
								fkCol.constraint_object_id = fk.object_id
								and fkIxCol.column_id is null
						)
				)
			then
				'KEY'

			else
				'GRP'
		end
	,FKRel = 1
from
	app.DimensionPartType dp
		inner join sys.objects dpObj on
			dpObj.object_id = object_id(dp.TableName)
		inner join sys.foreign_keys fk on
			fk.parent_object_id = dpObj.object_id
		inner join sys.objects dpParentObj on
			dpParentObj.object_id = fk.referenced_object_id
			and dpParentObj.schema_id = dpObj.schema_id
		inner join app.DimensionPartType parentDp on
			'base_' + parentDp.Name = dpParentObj.name
where
	not exists
	(
		select
			1
		from
			sys.foreign_key_columns fkCol
				inner join sys.columns pkTabCol on
					pkTabCol.object_id = fk.referenced_object_id
					and pkTabCol.column_id = fkCol.referenced_column_id
				inner join sys.columns tabCol on
					tabCol.object_id = fk.parent_object_id
					and tabCol.column_id = fkCol.parent_column_id
					and tabCol.name <> pkTabCol.name
		where
			fkCol.constraint_object_id = fk.object_id
	)

union

select
	DimensionPartTypeID = nonFkRel.DimensionPartTypeID
	,ParentDimensionPartTypeID = nonFkRel.ParentDimensionPartTypeID
	,RelationTypeID = nonFkRel.DimensionPartTypeRelationTypeID
	,FKRel = 0
from
	app.DimensionPartTypeNonFKRelation nonFkRel

GO
