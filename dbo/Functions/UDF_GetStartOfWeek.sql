/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the start of week for a given reference date based on your @@DATEFIRST setting

Parameters:

    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:

    @Result DATETIME2: The start of the week for the given @ReferenceDate based on your @@DATEFIRST setting

Remarks:

Samples:

    SET DATEFIRST 7 -- Sunday
    SET DATEFIRST 1 -- Monday

    SELECT [DBO].[UDF_GetStartOfWeek] (GETDATE())
    SELECT [DBO].[UDF_GetStartOfWeek] ('2014-02-03 12:45:13')

Change log:
    2015-01-13 | adss | Bug fix with DATEDIFF(WEEK...) (Issue #1248)
	
=============================================
*/
CREATE FUNCTION [dbo].[UDF_GetStartOfWeek] (@ReferenceDate DATETIME2)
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
		--DATEADD(WEEK, DATEDIFF(WEEK, @FirstOfWeekday, @ReferenceDate), @FirstOfWeekday)
		DATEADD(WEEK, DATEDIFF(DAY, @FirstOfWeekday, @ReferenceDate) / 7, @FirstOfWeekday)
	;

	RETURN @Result;

END

GO

