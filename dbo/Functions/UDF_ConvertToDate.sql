

CREATE FUNCTION [dbo].[UDF_ConvertToDate](@DateString NVARCHAR(50))
/*
Author		: Brijesh
Created On	: 02-Apr-2025
Description	: Handling date formats

Srno.       UpdatedBy						UpdateOn					Comments

*/
RETURNS DATETIME
AS
BEGIN
    DECLARE @ConvertedDate DATETIME;

    SET @ConvertedDate =
    (
        SELECT 
            CASE 
                WHEN TRY_CONVERT(DATETIME, @DateString, 103) IS NOT NULL THEN TRY_CONVERT(DATETIME, @DateString, 103)  -- DD/MM/YYYY
                WHEN TRY_CONVERT(DATETIME, @DateString, 105) IS NOT NULL THEN TRY_CONVERT(DATETIME, @DateString, 105)  -- DD-MM-YYYY
                WHEN TRY_CONVERT(DATETIME, @DateString, 101) IS NOT NULL THEN TRY_CONVERT(DATETIME, @DateString, 101)  -- MM/DD/YYYY
                WHEN TRY_CONVERT(DATETIME, @DateString, 120) IS NOT NULL THEN TRY_CONVERT(DATETIME, @DateString, 120)  -- YYYY-MM-DD
                WHEN TRY_CONVERT(DATETIME, @DateString, 102) IS NOT NULL THEN TRY_CONVERT(DATETIME, @DateString, 102)  -- YYYY.MM.DD
                ELSE NULL  -- Return NULL if no format matches
            END
    );

    RETURN @ConvertedDate;
END;

GO

