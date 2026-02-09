

CREATE FUNCTION [dbo].[CountHourMinute] (@minutes int)
RETURNS varchar(6)
AS
                begin

declare @test  varchar(6)
declare @hours  varchar(6)
declare @min  varchar(6)


if(@minutes >= 60 or @minutes < 0)
begin
                                set @hours =  CAST((@minutes / 60) AS VARCHAR(10))
                                set @min =  CAST((@minutes % 60) AS VARCHAR(10))
set @test = isnull(@hours,'00')+ ':' +isnull(@min,'00')
end
else
                set @test =  '00:'+CAST(@minutes AS VARCHAR(10))
return @test
END

GO

