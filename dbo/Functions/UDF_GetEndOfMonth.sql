/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the end of month for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The end of the month for the given @ReferenceDate

Remarks:

Samples:

    SELECT [DBO].[UDF_GetEndOfMonth] (GETDATE())
    SELECT [DBO].[UDF_GetEndOfMonth] ('2014-02-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetEndOfMonth] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result =
		[DBO].[UDF_GetEndOfDay](DATEADD(MONTH, DATEDIFF(MONTH, -1, @ReferenceDate), -1))
	;

	RETURN @Result;

END

GO

