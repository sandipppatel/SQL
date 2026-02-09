CREATE FUNCTION [dbo].[SplitLinkID]
(
    @String NVARCHAR(MAX),
    @Delimiter CHAR(1)
)
RETURNS @Output TABLE
(
    Id INT IDENTITY(1,1),
    Data NVARCHAR(100)
)
AS
BEGIN
    DECLARE @Start INT = 1, @End INT

    WHILE CHARINDEX(@Delimiter, @String, @Start) > 0
    BEGIN
        SET @End = CHARINDEX(@Delimiter, @String, @Start)

        INSERT INTO @Output (Data)
        VALUES (LTRIM(RTRIM(SUBSTRING(@String, @Start, @End - @Start))))

        SET @Start = @End + 1
    END

    IF @Start <= LEN(@String)
    BEGIN
        INSERT INTO @Output (Data)
        VALUES (LTRIM(RTRIM(SUBSTRING(@String, @Start, LEN(@String)))))
    END

    RETURN
END

GO

