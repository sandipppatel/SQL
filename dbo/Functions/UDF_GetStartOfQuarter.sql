/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the start of quarter for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The start of the quarter for the given @ReferenceDate

Remarks:

Samples:

    SELECT [DBO].[UDF_GetStartOfQuarter] (GETDATE())
    SELECT [DBO].[UDF_GetStartOfQuarter] ('2014-02-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetStartOfQuarter] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result =
		DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @ReferenceDate), 0)
	;

	RETURN @Result;

END

GO

