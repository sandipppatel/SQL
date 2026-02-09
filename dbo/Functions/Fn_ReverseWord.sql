CREATE FUNCTION [dbo].[Fn_ReverseWord]  (@source VARCHAR(MAX))
RETURNS VARCHAR(MAX) 

AS
BEGIN
	DECLARE @dest VARCHAR(MAX)
	DECLARE @lenght INT 

	SET @dest = ''

	WHILE LEN(@source) > 0
	BEGIN
		IF CHARINDEX(' ', @source) > 0
		BEGIN
			SET @dest = SUBSTRING(@source,0,CHARINDEX(' ', @source)) + ' ' + @dest
			SET @source = LTRIM(RTRIM(SUBSTRING(@source,CHARINDEX(' ', @source)+1,LEN(@source))))
		END
		ELSE
		BEGIN
			SET @dest = @source + ' ' + @dest
			SET @source = ''
		END
	END
		RETURN @dest
END

GO

