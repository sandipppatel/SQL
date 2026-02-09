/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the end of week for a given reference date based on your @@DATEFIRST setting

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The end of the week for the given @ReferenceDate based on your @@DATEFIRST setting

Remarks:

Samples:

    SET DATEFIRST 7 -- Sunday
    SET DATEFIRST 1 -- Monday

    SELECT [DBO].[UDF_GetEndOfWeek] (GETDATE())
    SELECT [DBO].[UDF_GetEndOfWeek] ('2014-02-03 12:45:13')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetEndOfWeek] (@ReferenceDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
		   ,@DayOfWeek INT = @@datefirst
	;

	DECLARE @FirstOfWeekday DATETIME2 = DATEADD(DAY, @DayOfWeek - 1, 0)
	;

	SELECT
		@Result =
		[DBO].[UDF_GetEndOfDay](DATEADD(DAY, 6, [DBO].[UDF_GetStartOfWeek](@ReferenceDate)))
	;

	RETURN @Result;

END

GO

