
CREATE PROCEDURE[Usp_SC_IU_UrlMapping]
    @ShortCode VARCHAR(10),
    @OriginalUrl VARCHAR(2048)
AS
BEGIN
    INSERT INTO UrlMappings (ShortCode, OriginalUrl)
    VALUES (@ShortCode, @OriginalUrl);
END

GO

