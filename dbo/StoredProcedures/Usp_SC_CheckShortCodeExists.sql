

CREATE PROCEDURE [Usp_SC_CheckShortCodeExists]
    @ShortCode VARCHAR(10)   
AS
BEGIN
    -- Check if the short code exists in the UrlMappings table
    IF EXISTS (SELECT 1 FROM UrlMappings WHERE ShortCode = @ShortCode)
    BEGIN
        -- Set the output parameter to 1 if the short code exists
        select ISExists=1;
    END
    ELSE
    BEGIN
        -- Set the output parameter to 0 if the short code does not exist
        select ISExists=0;
    END
END

GO

