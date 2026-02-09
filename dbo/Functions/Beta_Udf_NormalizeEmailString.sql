
CREATE FUNCTION [dbo].[Beta_Udf_NormalizeEmailString]
(
    @EmailString VARCHAR(MAX)
)
-- =============================================  
-- Author:  Brijesh
-- Create date: 13-Sep-2024
-- Description: Get multiple emails in proper format
-- =============================================  

RETURNS VARCHAR(MAX)
AS
BEGIN
    DECLARE @CleanedEmails VARCHAR(MAX) = '';
    DECLARE @Email VARCHAR(255);
    DECLARE @Pos INT = 1;

    -- Loop through each part of the semicolon-separated string
    WHILE CHARINDEX(';', @EmailString, @Pos) > 0
    BEGIN
        -- Extract each email
        SET @Email = LTRIM(RTRIM(SUBSTRING(@EmailString, @Pos, CHARINDEX(';', @EmailString, @Pos) - @Pos)));
        
        -- If the email is not NULL or empty, append it to the result with a semicolon
        IF @Email <> '' AND @Email IS NOT NULL
            SET @CleanedEmails = @CleanedEmails + @Email + ';';

        -- Move to the next position
        SET @Pos = CHARINDEX(';', @EmailString, @Pos) + 1;
    END;

    -- Handle the last part after the final semicolon
    SET @Email = LTRIM(RTRIM(SUBSTRING(@EmailString, @Pos, LEN(@EmailString) - @Pos + 1)));
    IF @Email <> '' AND @Email IS NOT NULL
        SET @CleanedEmails = @CleanedEmails + @Email;

    -- Remove any trailing semicolon
    SET @CleanedEmails = RTRIM(@CleanedEmails);

    RETURN @CleanedEmails;
END;

GO

