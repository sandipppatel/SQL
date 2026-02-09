-- =============================================
-- Author:		Brett Wertz
-- Create date: Jul 22 2021
-- Description:	Removes the spaces, white space, tabs, carriage returns, line feeds, etc
--              from the right side of the input string.
-- =============================================
CREATE FUNCTION [dbo].[UDF_RightTrimX](@str VARCHAR(MAX)) RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE @trimchars VARCHAR(10)
	SET @trimchars = CHAR(9) -- tab
		+ CHAR(10) -- line break
		+ CHAR(13) -- carriage return
		+ CHAR(32) -- space
	IF @str LIKE '%[' + @trimchars + ']'
		SET @str = REVERSE(dbo.UDF_LeftTrimX(REVERSE(@str)))
	RETURN @str
END

GO

