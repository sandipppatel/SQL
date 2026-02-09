/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the start of month for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The start of the month for the given @ReferenceDate

Remarks:

Samples:

    SELECT [DBO].[UDF_GetStartOfMonth] (GETDATE())
    SELECT [DBO].[UDF_GetStartOfMonth] ('2014-02-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetStartOfMonth] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SET @ReferenceDate = CONVERT(DATE, @ReferenceDate);

	SELECT
		@Result =
		DATEADD(MONTH, DATEDIFF(MONTH, 0, @ReferenceDate), 0)
	;

	RETURN @Result;

END

GO

