CREATE PROCEDURE [sp_GetRowSize](@Tablename varchar(100),@PKcol varchar(100), @Expression varchar(200) )
AS 
BEGIN
declare @dynamicsql varchar(max)--,@Tablename varchar(100)='RequirementMaster',@pkcol varchar(100)='RequirementJobDescription'

-- A @pkcol can be used to identify max/min length row
set @dynamicsql = 'select ' + @PkCol +' , (0'

-- traverse each record and calculate the datalength
select @dynamicsql = @dynamicsql + ' + isnull(datalength(' + name + '), 1)' 
	from syscolumns where id = object_id(@Tablename)
set @dynamicsql = @dynamicsql + ') as rowsize from ' + @Tablename + ' WITH(NOLOCK) WHere ' + @Expression + 'order by 1'

--Select @dynamicsql
exec (@dynamicsql)

END

GO

