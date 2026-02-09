/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the end of year for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The end of the year for the given @ReferenceDate

Remarks:

Samples:

    SELECT [DBO].[UDF_GetEndOfYear] (GETDATE())
    SELECT [DBO].[UDF_GetEndOfYear] ('2013-02-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetEndOfYear] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result =
		[DBO].[UDF_GetEndOfDay](DATEADD(YEAR, DATEDIFF(YEAR, -1, @ReferenceDate), -1))
	;

	RETURN @Result;

END

GO

