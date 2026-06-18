SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [app].[Support_Update_FCObjectEvent_Parameters]
(
    @INSIKT_SYS nvarchar(max) -- SYS-databas där FCObject finns
    ,@FCObjectTypeID int -- FCObjectTypeID
    ,@EventFilter nvarchar(max)  = null -- Like-villkor som filtrerar vilka event som ska genereras, NULL = samtliga FCObjectEvent event.
)
as
begin try

if LEN(@EventFilter) = 0 or @EventFilter is null
    set @EventFilter = N'%'
  
declare
    @EventValidationUpdate nvarchar(max)
    ,@EventHandlerProc nvarchar(max)
  
declare @DynSQL nvarchar(max)
select
     @DynSQL = N'
;With FCPropertyrData as
(
    select
        ID, FCObjectTypeID, FCObjectPropertyControlID, FCObjectPropertyDatatypeID, Name
        ,ParameterName = cast(p.Name as nvarchar(max))
        ,InValidCharAt = cast(PATINDEX(''%[^a-z0-9 åäö]%'', p.Name) as int)
    from
        ' + @INSIKT_SYS + N'.dbo.FCObjectProperty p
    where
        p.isDeleted = 0
    union all
    select
        prev.ID, prev.FCObjectTypeID, prev.FCObjectPropertyControlID, prev.FCObjectPropertyDatatypeID, prev.Name
        ,ParameterName = cast(left(prev.ParameterName, prev.InValidCharAt - 1) + SUBSTRING(prev.ParameterName,  prev.InValidCharAt + 1, 1000) as nvarchar(max))
        ,InValidCharAt = cast(PATINDEX(''%[^a-z0-9_åäö]%'', left(prev.ParameterName, prev.InValidCharAt - 1) + SUBSTRING(prev.ParameterName,  prev.InValidCharAt + 1, 1000)) as int)
    from
        FCPropertyrData prev
    where
        prev.InValidCharAt > 0
)
,
FCPropertyParameter as
(
    select
        p.ID, p.FCObjectTypeID, p.FCObjectPropertyControlID, p.FCObjectPropertyDatatypeID, p.Name
        ,ParameterName = N''@'' + REPLACE(ParameterName, '' '', ''_'')
        ,DataType = dt.Name
        ,SqlDataType =
            case dt.Name
                when ''string'' then ''nvarchar(3000)''
                when ''bit'' then ''bit''
                when ''int'' then ''int''
                when ''float'' then ''float''
                when ''datetime'' then ''datetime''
            end
        ,ToEventMessageStr =
            case dt.Name
                when ''string'' then N'''''''''''''''''' + cast(@'' + REPLACE(ParameterName, '' '', ''_'') + N'' as nvarchar(max)) + ''''''''''''''''''
                when ''datetime'' then N'''''''''''''''''' + convert(nvarchar(max), @'' + REPLACE(ParameterName, '' '', ''_'') + N'', 121) + ''''''''''''''''''
                else N''cast(@'' + REPLACE(ParameterName, '' '', ''_'') + N'' as nvarchar(max))''
            end
    from
        FCPropertyrData p
            inner join ' + @INSIKT_SYS + N'.dbo.FCObjectPropertyDatatype dt on
                dt.ID = p.FCObjectPropertyDatatypeID
    where
        p.InValidCharAt = 0
  
)
,
FCEvents as
(
    select
        EventName = cast(e.EventName as nvarchar(max))
        ,RowNr = ROW_NUMBER() over (order by EventName)
    from
    (
        values
            (N''FCObject_Deleted'')
            ,(N''FCObject_Deleting'')
            ,(N''FCObject_Inserted'')
            ,(N''FCObject_Inserting'')
            ,(N''FCObject_UnDeleted'')
            ,(N''FCObject_UnDeleting'')
            ,(N''FCObject_Updated'')
            ,(N''FCObject_Updating'')
          
    ) e(EventName)
    where
        e.EventName like @EventFilter
)
select
    @EventValidationUpdate =
    CAST(
N''delete from ' + @INSIKT_SYS + N'.dbo.EventValidation where FCObjectTypeID = '' + CAST(fcObjectType.ID as nvarchar(12))  + '' and EventName like '''''' + REPLACE(@EventFilter, N'''''''', N'''''''''''') + N'''''';
insert into ' + @INSIKT_SYS + N'.dbo.EventValidation(EventName, SQLQuery, FCObjectTypeID)''  as nvarchar(max))
+
(
select N''
'' +    IIF(e.RowNr > 1, N''union all '', N'''') + N''select
    EventName = '''''' + e.EventName + N''''''
    ,SQLQuery = ''''exec '' + QUOTENAME(DB_NAME()) +  N''.[insikt].''+ quotename(N''FCObject_EventValidation_'' + fcObjectType.Name) + N''
    @EventName = '''''''''' + e.EventName + ''''''''''
    ,@ID = @ID
    ,@FCObjectID = @FCObjectID
    ,@FCVersionID = @FCVersionID
    ,@ElementKey = @ElementKey
    ,@UserID = @UserID''
    +
    (
    select N''
    ,'' + p.ParameterName + N'' = '' +  p.ParameterName
    from
        FCPropertyParameter p
    where
        p.FCObjectTypeID = fcObjectType.ID
    FOR XML PATH, TYPE
    ).value(N''.[1]'', N''nvarchar(max)'')
    + N''''''
    ,FCObjectTypeID = '' + CAST(fcObjectType.ID as nvarchar(12))
from
    FCEvents e
FOR XML PATH, TYPE
).value(N''.[1]'', N''nvarchar(max)'')

from
    ' + @INSIKT_SYS + N'.dbo.FCObjectType fcObjectType
where
    fcObjectType.ID = @FCObjectTypeID
'
declare @DynSQLParams nvarchar(max) = '@FCObjectTypeID int, @EventFilter nvarchar(max), @EventValidationUpdate nvarchar(max) output'
exec sys.sp_executesql
    @stmt = @DynSQL
    ,@params = @DynSQLParams
    ,@FCObjectTypeID = @FCObjectTypeID
    ,@EventFilter = @EventFilter
    ,@EventValidationUpdate = @EventValidationUpdate output
print '--'
print '-- Uppdatera parametrar i EventValidation'
print '--'
print '-- Proceduren uppdaterar de EventValidation du vill ha med alla parametrar.' 
print '-- Ta gärna bort de parametrar du inte behöver i SQLQuery-delen av EventValidation så blir det mer överskådligt.'
print '-- OBS! Glöm inte att lägga till de nya parametrarna i SQLQuery-delen av EventValidation.'
exec app.PrintMax @EventValidationUpdate
print 'GO'
end try
begin catch
    throw;
end catch

GO
