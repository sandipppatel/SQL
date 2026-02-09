/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the end of day for a given reference date

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The end of the day for the given @ReferenceDate (time value is set to 23:59:59.9999999)

Remarks:

Samples:

    SELECT [DBO].[UDF_GetEndOfDay] (GETDATE())
    SELECT [DBO].[UDF_GetEndOfDay] ('2014-05-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetEndOfDay] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result =
		CONVERT(DATETIME2, CONVERT(NVARCHAR, CONVERT(DATE, @ReferenceDate), 121) + ' 23:59:59.9999999')
	;

	RETURN @Result;

END

GO

