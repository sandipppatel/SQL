
CREATE PROCEDURE [dbo].[sp_generate_inserts]
    @table_name NVARCHAR(776),
    @where_clause NVARCHAR(MAX) = ''
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @columnList NVARCHAR(MAX) = '';
    DECLARE @valueList NVARCHAR(MAX) = '';
    DECLARE @sql NVARCHAR(MAX) = '';
    DECLARE @query NVARCHAR(MAX);

    -- Get the list of columns
    SELECT @columnList = STRING_AGG(QUOTENAME(name), ', ')
    FROM sys.columns
    WHERE object_id = OBJECT_ID(@table_name)
      AND is_computed = 0;

    -- Construct SELECT for value formatting
    SELECT @valueList = STRING_AGG(
        'ISNULL(' +
        'CASE WHEN ' + QUOTENAME(name) + ' IS NULL THEN ''NULL''' +
        ' WHEN ' + QUOTENAME(name) + ' LIKE ''%'' THEN ''''''''' + REPLACE(CAST(' + QUOTENAME(name) + ' AS NVARCHAR(MAX)), '''', '''''''') + '''''''''' +
        ' ELSE ''''''' + REPLACE(CAST(' + QUOTENAME(name) + ' AS NVARCHAR(MAX)), '''', '''''''') + '''''''''' +
        ' END, ''NULL'')',
        ' + '', '' + '
    )
    FROM sys.columns
    WHERE object_id = OBJECT_ID(@table_name)
      AND is_computed = 0;

    -- Compose final dynamic SQL
    SET @sql = '
    DECLARE @s NVARCHAR(MAX) = '''';
    SELECT @s = @s + ''INSERT INTO ' + QUOTENAME(@table_name) + ' (' + @columnList + ') VALUES ('' + ' + @valueList + ' + '');'' + CHAR(13)
    FROM ' + QUOTENAME(@table_name) +
    CASE 
        WHEN LEN(@where_clause) > 0 THEN ' WHERE ' + @where_clause 
        ELSE '' 
    END + ';
    PRINT @s;';

    EXEC sp_executesql @sql;
END;

GO

