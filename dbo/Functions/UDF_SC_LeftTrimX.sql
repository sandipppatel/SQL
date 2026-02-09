
CREATE FUNCTION [dbo].[UDF_SC_LeftTrimX](@str VARCHAR(MAX)) 
-- =============================================
-- Author:		Aravindhan
-- Create date: MAY 22 2021
-- Description:	Removes the spaces, white space, tabs, carriage returns, line feeds, etc
--              from the left side of the input string.
-- =============================================
RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE @trimchars VARCHAR(10)
	SET @trimchars = CHAR(9) -- tab
		+ CHAR(10) -- line break
		+ CHAR(13) -- carriage return
		+ CHAR(32) -- space
	IF @str LIKE '[' + @trimchars + ']%' 
		SET @str = SUBSTRING(@str, PATINDEX('%[^' + @trimchars + ']%', @str), LEN(@str))
	RETURN @str
END

GO

