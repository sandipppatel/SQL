

CREATE PROCEDURE [Usp_SC_Get_OriginalUrlByShortCode]
    @ShortCode VARCHAR(10)
AS
BEGIN
    SELECT OriginalUrl
    FROM UrlMappings
    WHERE ShortCode = @ShortCode;
END

GO

