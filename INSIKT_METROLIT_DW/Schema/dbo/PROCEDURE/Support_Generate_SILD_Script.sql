SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[Support_Generate_SILD_Script]  
(
    @Mode int = 0 -- 0 = select, 1 = insert, 2 = list tables, 3 = delete
    ,@AllVersions int = 0 -- 0 = only specified version, 1 = all versions
    ,@Debug int = 0

) as

set nocount on
-- declare @Debug int = 1
-- declare @Mode int = 0 -- 0 = select, 1 = insert, 2 = list tables, 3 = delete
-- declare @AllVersions int = 0

drop table if exists #QueryParts

declare @DynSQL nvarchar(max) = null

;with Tables as (
select
    ObjectID = t.object_id
    ,Query =   
                    N'select ¤column_placeholder¤' 
                    + N' from ' + concat(quotename(s.name), '.', quotename(t.name)) 
                    + N' f ¤join_placeholder¤'
                    + N' ¤groupby_placeholder¤'
    ,TableName = concat(quotename(s.name), '.', quotename(t.name))
    ,HasFCProjectID = (select name from sys.columns where object_id = t.object_id and (name = 'FCProjectID' or name like 'FCProjectID_%'))
    ,HasFCVersionID = (select name from sys.columns where object_id = t.object_id and (name = 'FCVersionID' or name like 'FCVersionID_%'))
    ,HasCDC_ID = (select name from sys.columns where object_id = t.object_id and name = 'CDC_ID')
-- select * 
from
    sys.tables t
    inner join sys.schemas s on t.schema_id = s.schema_id
)
,UpdatedQueries as (
select
    ObjectID
    ,Query
    ,UpdatedQuery = replace(replace(Query, N'¤column_placeholder¤', concat_ws(N', ',N'f.' + HasFCProjectID, isnull(N'f.' + HasFCVersionID, N'v.FCVersionID')))
                        , N'¤join_placeholder¤'
                        , iif(f.HasFCProjectID is not null and f.HasFCVersionID is null,
                            N' inner join insikt.FCProject_Versions v on v.FCProjectID = f.FCProjectID'
                            ,N'')
    )
    ,HasFCProjectID
    ,HasFCVersionID
from
    Tables f
where
    Query is not null
    and HasFCProjectID is not null
),
TableColumnSpec as (
select
    t.ObjectID
    -- ,Columns = string_agg(c.name, N', ')
    ,ColumnName = quotename(c.name)
    ,ColumnNameGroupBy = 'f.' + quotename(c.name)
    ,DataType = ty.name
    ,Columnspecification = concat(quotename(c.name), ' = ', 
        case ty.name
            when 'decimal' then N'sum(f.' + quotename(c.name) + N')'
            when 'numeric' then N'sum(f.' + quotename(c.name) + N')'
            when 'int' then 
                case 
                    when c.Name = N'FCProjectID' then
                        '@FCProjectID'
                    when c.Name = N'FCVersionID' then
                        '@FCVersionID'
                    when c.Name = N'Incupdate' then
                        '1'
                    when c.Name = N'IncupdateAnalysis' then
                        '1'
                    when c.Name = N'ExistsInWriteTable' then
                        '0'
                    else
                        N'f.' + quotename(c.name)
                end
            -- when 'int' then N'sum(f.' + c.name + N')'
            -- when 'bigint' then N'sum(f.' + c.name + N')'
            -- when 'smallint' then N'sum(f.' + c.name + N')'
            -- when 'tinyint' then N'sum(f.' + c.name + N')'
            -- when 'bit' then N'sum(f.' + c.name + N')'
            when 'bigint' then N'f.' + quotename(c.name)
            when 'smallint' then N'f.' + quotename(c.name)
            when 'tinyint' then N'f.' + quotename(c.name)
            when 'bit' then
                case 
                    when c.Name = N'FCProjectID' then
                        '@FCProjectID'
                    when c.Name = N'FCVersionID' then
                        '@FCVersionID'
                    when c.Name = N'Incupdate' then
                        '1'
                    when c.Name = N'IncupdateAnalysis' then
                        '1'
                    when c.Name = N'ExistsInWriteTable' then
                        '0'
                    else
                        N'f.' + quotename(c.name)
                end
            when 'float' then N'sum(f.' + quotename(c.name) + N')'
            when 'real' then N'sum(f.' + quotename(c.name) + N')'
            when 'money' then N'sum(f.' + quotename(c.name) + N')'
            when 'smallmoney' then N'sum(f.' + quotename(c.name) + N')'
            when 'date' then N'max(f.' + quotename(c.name) + N')'
            when 'datetime2' then N'max(f.' + quotename(c.name) + N')'
            when 'datetimeoffset' then N'max(f.' + quotename(c.name) + N')'
            when 'datetime' then N'getutcdate()'
            when 'smalldatetime' then N'max(f.' + quotename(c.name) + N')'
            when 'nvarchar'  then case when c.Name = 'AuditUser' then '@AuditUser' else N'max(f.' + quotename(c.name) + N')' end --else N'null' end
            when 'varchar'  then case when c.Name = 'AuditUser' then '@AuditUser' else N'max(f.' + quotename(c.name) + N')' end
            else N'f.' + quotename(c.name)
        end)
    ,ColumnGroupBy = 
        case ty.name
            when 'decimal' then 0
            when 'int' then 
                case 
                    when c.Name = N'FCProjectID' then
                        0
                    when c.Name = N'FCVersionID' then
                        0
                    when c.Name = N'Incupdate' then
                        0
                    when c.Name = N'IncupdateAnalysis' then
                        0
                    when c.Name = N'ExistsInWriteTable' then
                        0
                    else
                        1
                end
            when 'bigint' then 1
            when 'smallint' then 1
            when 'tinyint' then 1
            when 'bit' then
                case 
                    when c.Name = N'FCProjectID' then
                        0
                    when c.Name = N'FCVersionID' then
                        0
                    when c.Name = N'Incupdate' then
                        0
                    when c.Name = N'IncupdateAnalysis' then
                        0
                    when c.Name = N'ExistsInWriteTable' then
                        0
                    else
                        1
                end
            when 'float' then 0
            when 'real' then 0
            when 'money' then 0
            when 'smallmoney' then 0
            when 'date' then 1
            when 'datetime2' then 1
            when 'datetimeoffset' then 1
            when 'datetime' then 0
            when 'smalldatetime' then 1
            else 0
        end
    ,t.Query
    ,t.TableName
    ,t.HasFCProjectID
    ,t.HasFCVersionID
    ,t.HasCDC_ID
    ,IsWriteTable = iif(t.HasFCProjectID <> 'FCProjectID' and t.HasFCProjectID is not null, 1, 0)
from Tables t
    inner join sys.columns c on t.ObjectID = c.object_id
    inner join sys.types ty on c.user_type_id = ty.user_type_id
-- where Query like '%fact_projekt%'
where 
    HasFCProjectID is not null
    and c.is_identity = 0
    -- and t.ObjectID = 507148852
),
QueryParts as (
select
    -- SelectQuery = substring(reverse(string_agg(concat(Columnspecification,char(13) + char(10)), N',')))
    -- ,GroupBy = string_agg(iif(ColumnGroupBy = 1, concat(ColumnNameGroupBy, char(13) + char(10)), null), N',')
    VariableDeclarations = concat(
        N'declare' + char(13) + char(10)
        ,char(9) + N'@SourceFCProjectID int = ,' + char(13) + char(10)
        ,char(9) + N'@SourceFCVersionID int = ,' + char(13) + char(10)
        ,char(9) + N'@FCProjectID int = ,' + char(13) + char(10)
        ,char(9) + N'@FCVersionID int = ,' + char(13) + char(10)
        ,char(9) + N'@AuditUser nvarchar(500) = ' + char(13) + char(10)
    )
    ,Safeguard = N'--Remove this statement in order to run the query' + char(13) + char(10) + 'print ''Läs instruktionerna för att köra'''
    + char(13) + char(10) + 'return' + char(13) + char(10) + char(13) + char(10)
    ,InsertColumns = string_agg(cast(char(9) + t.ColumnName as nvarchar(max)), N', ' + char(13) + char(10))
    ,InsertTable = t.TableName
    ,SelectQuery = string_agg(cast(char(9) + t.Columnspecification as nvarchar(max)), N', ' + char(13) + char(10))
    ,GroupBy = string_agg(cast(iif(t.ColumnGroupBy = 1, concat(cast(t.ColumnNameGroupBy as nvarchar(max)), char(13) + char(10)), null) as nvarchar(max)), char(9) + N',')
    ,FromTable = concat(t.TableName, ' f')
    ,TableName = t.TableName
    ,Query = t.Query
    ,WhereClause = concat(
        case when t.HasFCProjectID is not null then concat(char(9), ' and f.', quotename(t.HasFCProjectID), ' = @SourceFCProjectID') else N'' end
        ,case when t.HasFCVersionID is not null and @AllVersions = 0 then concat(char(13), char(10), char(9),  ' and f.', quotename(t.HasFCVersionID), ' = @SourceFCVersionID') else N'' end
        -- ,case when t.HasCDC_ID is not null then N' and f.CDC_ID = @CDC_ID' else N'' end
    )
    ,IsWriteTable = t.IsWriteTable
    ,HasFCProjectID = t.HasFCProjectID
    ,HasFCVersionID = t.HasFCVersionID
    ,HasCDC_ID = t.HasCDC_ID
    -- ,*
    -- ,HasFCProjectID = t.HasFCProjectID
    -- ,HasFCVersionID = t.HasFCVersionID
    -- ,HasCDC_ID = t.HasCDC_ID
from
    TableColumnSpec t
-- where
--     t.HasCDC_ID is null
--     and t.IsWriteTable = 0
group by
    t.TableName
    ,t.Query
    ,t.HasFCProjectID
    ,t.HasFCVersionID
    ,t.HasCDC_ID
    ,t.IsWriteTable
)
select
    *
into #QueryParts
from
    QueryParts qp

if @Mode = 1 -- insert
begin
select
    @DynSQL = 
        qp.Safeguard 
        + qp.VariableDeclarations 
        + string_agg(
        cast(concat(
        N'---' + char(13) + char(10) 
        ,N'--- START ' + qp.TableName + char(13) + char(10) 
        ,N'---' + char(13) + char(10) 
        ,N'insert into ', qp.InsertTable, char(13) + char(10), N' (', char(13) + char(10), qp.InsertColumns, N')', char(13) + char(10)
        ,N'select ', char(13) + char(10), qp.SelectQuery, char(13) + char(10)
        ,N'from ', qp.FromTable, char(13) + char(10)
        ,N'where 1=0', char(13) + char(10)
        ,qp.WhereClause, char(13) + char(10)
        ,iif(qp.GroupBy is not null and qp.GroupBy <> '', concat(N'group by ', char(13) + char(10), char(9), qp.GroupBy), '')
    ,N'---' + char(13) + char(10) 
    + N'--- END ' + qp.TableName + char(13) + char(10) 
    + N'---' + char(13) + char(10) 
    ) as nvarchar(max))
    , N'' + char(13) + char(10) + char(13) + char(10)

    ) within group (order by qp.TableName)
from
    #QueryParts qp
where
    qp.HasFCProjectID is not null
    and qp.HasCDC_ID is null
    and qp.IsWriteTable = 0
group by
    qp.Safeguard
    ,qp.VariableDeclarations
end
else if @Mode = 2 -- list tables
begin
select
    @DynSQL = 
        '/*' + char(13) + char(10)
        + string_agg(cast(qp.TableName as nvarchar(max)), char(13) + char(10))
        + char(13) + char(10) + '*/'
from
    #QueryParts qp
end
else if @Mode = 0 -- select
begin
select
    @DynSQL = 
        qp.Safeguard 
        + qp.VariableDeclarations 
        + string_agg(
        cast(concat(
        N'---' + char(13) + char(10) 
        ,N'--- START ' + qp.TableName + char(13) + char(10) 
        ,N'---' + char(13) + char(10) 
        ,N'select ', char(13) + char(10), qp.SelectQuery, char(13) + char(10)
        ,N'from ', qp.FromTable, char(13) + char(10)
        ,N'where 1=1', char(13) + char(10)
        -- char for tab is 9
        ,qp.WhereClause, char(13) + char(10)
        ,iif(qp.GroupBy is not null and qp.GroupBy <> '', concat(N'group by ', char(13) + char(10), char(9), qp.GroupBy), '')
    ,N'---' + char(13) + char(10) 
    + N'--- END ' + qp.TableName + char(13) + char(10) 
    + N'---' + char(13) + char(10) 
    ) as nvarchar(max))
    , N'' + char(13) + char(10) + char(13) + char(10)

    ) within group (order by qp.TableName)
from
    #QueryParts qp
where
    qp.HasFCProjectID is not null
    and qp.IsWriteTable = 0
group by
    qp.Safeguard
    ,qp.VariableDeclarations
end
else if @Mode = 3 -- delete
begin
select
    @DynSQL = 
        qp.Safeguard 
        + qp.VariableDeclarations 
        + string_agg(
        cast(concat(
        N'---' + char(13) + char(10) 
        ,N'--- START ' + qp.TableName + char(13) + char(10) 
        ,N'---' + char(13) + char(10) 
        ,N'delete f from ', qp.FromTable, char(13) + char(10)
        ,N'where 1=0', char(13) + char(10)
        -- char for tab is 9
        ,qp.WhereClause, char(13) + char(10)
    ,N'---' + char(13) + char(10) 
    + N'--- END ' + qp.TableName + char(13) + char(10) 
    + N'---' + char(13) + char(10) 
    ) as nvarchar(max))
    , N'' + char(13) + char(10) + char(13) + char(10)

    ) within group (order by qp.HasCDC_ID asc,qp.TableName)
from
    #QueryParts qp
-- where
--     qp.HasFCProjectID is not null
    -- and qp.IsWriteTable = 0
group by
    qp.Safeguard
    ,qp.VariableDeclarations
end

else
begin
    select DynSQL = '--- No mode selected, nothing to do ---'
end

exec app.PrintMax @DynSQL

if @Debug = 1
begin
    select @DynSQL
    -- select * from #FCProject_TriggerOnEvent_Incupdate
end

 
GO
