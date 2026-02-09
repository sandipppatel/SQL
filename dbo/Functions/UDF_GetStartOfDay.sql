/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the start of day for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The start of the day for the given @ReferenceDate (time value is set to 00:00:00)

Remarks:

Samples:

    SELECT [DBO].[UDF_GetStartOfDay] (GETDATE())
    SELECT [DBO].[UDF_GetStartOfDay] ('2014-05-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetStartOfDay] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result =
		CONVERT(DATETIME2, CONVERT(DATE, @ReferenceDate))
	;

	RETURN @Result;

END

GO

