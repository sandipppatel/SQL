-- Reusable Function (Optional)
CREATE FUNCTION [dbo].[ToSlug] (@text NVARCHAR(255))
RETURNS NVARCHAR(255)
AS
BEGIN
    SET @text = LOWER(@text)
    SET @text = REPLACE(@text, '/', '-')
    SET @text = REPLACE(@text, '(', '-')
    SET @text = REPLACE(@text, ')', '-')
    SET @text = REPLACE(@text, ' ', '-')
    SET @text = REPLACE(@text, '"', '')
    -- Remove double hyphens
    WHILE CHARINDEX('--', @text) > 0
        SET @text = REPLACE(@text, '--', '-')
    -- Trim leading/trailing hyphen
    IF LEFT(@text, 1) = '-' SET @text = RIGHT(@text, LEN(@text)-1)
    IF RIGHT(@text, 1) = '-' SET @text = LEFT(@text, LEN(@text)-1)
    RETURN @text
END

GO

