

CREATE FUNCTION [dbo].[GetTimeFromMinutes] (@minutes int)
/*
	Owner Name	: Sandip Patel
	Created On	: 21/11/2016
	Description	: This Function is used for get the time in HH:MM formate from given total minutes.
	Peremeters	: Select [dbo].[GetTimeFromMinutes] (12451)
*/
	RETURNS varchar(6)
AS
BEGIN
	
declare @test  varchar(6) 
declare @hours  varchar(6)
declare @min  varchar(6)


if(@minutes >= 60 or @minutes < 0)
begin
		set @hours =  CAST((@minutes / 60) AS VARCHAR(10))
		set @min =  CAST((@minutes % 60) AS VARCHAR(10))
		IF LEN(@min)=1
		  BEGIN
				SET @min = CONCAT('0',@MIN) 
		  END
set @test = isnull(@hours,'00')+ ':' +isnull(@min,'00')
end
else
	set @test =  '00:'+CAST(@minutes AS VARCHAR(10))
RETURN @test
END

GO

