--Ej:exec dbo.GenerarComparador 'bvq_backoffice.htpcupon','bvq_backoffice.newhtpcupon','htp_id'
CREATE procedure dbo.GenerarComparador
--declare
    @Table1 sysname = 'dbo.TableA',
    @Table2 sysname = 'dbo.TableB',
    @KeyColumn nvarchar(max) = 'concat(<x>.Id,<x>.Corte)'
as
begin
if charindex('<x>.',@KeyColumn)=0
    set @KeyColumn='<x>.'+@KeyColumn--default

declare @KeyColumnA nvarchar(max) = replace(@KeyColumn,'<x>','a')
declare @KeyColumnB nvarchar(max) = replace(@KeyColumn,'<x>','b')

DECLARE
    @ObjectId int = OBJECT_ID(@Table1),
    @sql nvarchar(max) = N'',
    @Values nvarchar(max) = N'';
    
SELECT
    @Values = @Values +
    CASE WHEN @Values <> '' THEN ',' + CHAR(13) ELSE '' END +
    '(''' + c.name + ''',' +

    CASE
        WHEN t.name IN ('float','real')
            THEN 'CONVERT(nvarchar(max),CAST(a.[' + c.name + '] AS decimal(38,4))) collate modern_spanish_ci_as'

        WHEN t.name IN ('datetime','smalldatetime','date','datetime2','datetimeoffset')
            THEN 'CONVERT(nvarchar(50),a.[' + c.name + '],126) collate modern_spanish_ci_as'

        WHEN t.name = 'time'
            THEN 'CONVERT(nvarchar(50),a.[' + c.name + '],114) collate modern_spanish_ci_as'

        WHEN t.name = 'bit'
            THEN 'CONVERT(nvarchar(1),a.[' + c.name + ']) collate modern_spanish_ci_as'

        WHEN t.name IN ('binary','varbinary','image')
            THEN 'master.sys.fn_varbintohexstr(a.[' + c.name + ']) collate modern_spanish_ci_as'

        WHEN t.name = 'uniqueidentifier'
            THEN 'CONVERT(nvarchar(36),a.[' + c.name + ']) collate modern_spanish_ci_as'

        ELSE
            'CONVERT(nvarchar(max),a.[' + c.name + ']) collate modern_spanish_ci_as'
    END
    + ',' +

    CASE
        WHEN t.name IN ('float','real')
            THEN 'CONVERT(nvarchar(max),CAST(b.[' + c.name + '] AS decimal(38,4))) collate modern_spanish_ci_as'

        WHEN t.name IN ('datetime','smalldatetime','date','datetime2','datetimeoffset')
            THEN 'CONVERT(nvarchar(50),b.[' + c.name + '],126) collate modern_spanish_ci_as'

        WHEN t.name = 'time'
            THEN 'CONVERT(nvarchar(50),b.[' + c.name + '],114) collate modern_spanish_ci_as'

        WHEN t.name = 'bit'
            THEN 'CONVERT(nvarchar(1),b.[' + c.name + ']) collate modern_spanish_ci_as'

        WHEN t.name IN ('binary','varbinary','image')
            THEN 'master.sys.fn_varbintohexstr(b.[' + c.name + ']) collate modern_spanish_ci_as'

        WHEN t.name = 'uniqueidentifier'
            THEN 'CONVERT(nvarchar(36),b.[' + c.name + ']) collate modern_spanish_ci_as'

        ELSE
            'CONVERT(nvarchar(max),b.[' + c.name + ']) collate modern_spanish_ci_as'
    END
    + ')'
FROM sys.columns c
JOIN sys.types t
    ON c.user_type_id = t.user_type_id
WHERE c.object_id = @ObjectId
  AND c.name <> @KeyColumn
ORDER BY c.column_id;

SET @sql = '
SELECT
    COALESCE(' + @KeyColumnA + ',' + @KeyColumnB + ') AS id,
    v.ColumnName,
    v.ValueInTableA,
    v.ValueInTableB
    into CheckHistory
FROM ' + @Table1 + ' a
FULL OUTER JOIN ' + @Table2 + ' b
    ON ' + @KeyColumnA + ' = ' + @KeyColumnB + '
CROSS APPLY
(
VALUES
' + @Values + '
) v(ColumnName,ValueInTableA,ValueInTableB)
WHERE ISNULL(v.ValueInTableA,''<NULL>'')
   <> ISNULL(v.ValueInTableB,''<NULL>'')
ORDER BY 1,2;
';

exec sp_executesql @sql;
end
