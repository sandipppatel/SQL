/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the start of year for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The start of the year for the given @ReferenceDate

Remarks:

Samples:

    SELECT [DBO].[UDF_GetStartOfYear] (GETDATE())
    SELECT [DBO].[UDF_GetStartOfYear] ('2013-05-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetStartOfYear] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SET @ReferenceDate = CONVERT(DATE, @ReferenceDate);

	SELECT
		@Result =
		DATEADD(YEAR, DATEDIFF(YEAR, 0, @ReferenceDate), 0)
	;

	RETURN @Result;

END

GO

