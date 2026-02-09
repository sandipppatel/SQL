

CREATE FUNCTION [dbo].[fnStringToStringArray]
(	
	@CommaSeparatedString varchar(max)
)
RETURNS @TB TABLE (ID varchar(100))
AS
BEGIN
	DECLARE @XML AS XML
	DECLARE @Delimiter AS CHAR(1) =','
	SET @XML = CAST(('<X>'+REPLACE(@CommaSeparatedString,@Delimiter ,'</X><X>')+'</X>') AS XML)
	DECLARE @temp TABLE ([Text] nvarchar(100))
	INSERT INTO @TB
		SELECT N.value('.', 'NVARCHAR(100)') AS [Text] FROM @XML.nodes('X') AS T(N)
	RETURN;
END

GO

