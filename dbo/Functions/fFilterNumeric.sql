CREATE FUNCTION [dbo].[fFilterNumeric]
(
@Src nvarchar(550)
)
RETURNS nvarchar(550)
AS 
BEGIN
declare @Res nvarchar(255)
declare @i int, @l int, @c char

set @Src=rtrim(ltrim(@Src))

select @i=1, @l=len(@Src)
SET @Res = ''


while @i<=@l
begin
   set @c=upper(substring(@Src,@i,1))
    IF  isnumeric(@c)=1
		begin
			SET @Res = @Res + @c
		end
	else
		begin
			set @i=@l
		end
   set @i=@i+1
end

return(@res)
END

GO

