
CREATE FUNCTION [dbo].[UDF_SC_GetFirstWeekdayInMonth] (@DayOfWeek INT
, @ReferenceDate DATETIME2)
/*
=============================================
Author:         Sunil Patel
Create date:    20th May 2022
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the first occurence of a given weekday in a month

Parameters:
    
    @DayOfWeek INT: The day of week you search for; see remarks for supported values
    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:
    
    @Result DATETIME2: The first occurence of a given weekday in a month

Remarks:

    Supported values for parameter @DayOfWeek
        1 = Monday
        2 = Tuesday
        3 = Wednesday
        4 = Thursday
        5 = Friday
        6 = Saturday
        0 or 7 = Sunday

Samples:

    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (0, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (1, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (2, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (3, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (4, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (5, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (6, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetFirstWeekdayInMonth] (7, GETDATE())

Change log:
    
=============================================
*/

RETURNS DATE
AS
BEGIN
	DECLARE @Result DATE = NULL
	;

	SELECT
		@Result =
		DATEADD(
		DAY
		, 7
		, dbo.[UDF_SC_GetLastWeekdayInMonth](@DayOfWeek, DATEADD(MONTH, -1, @ReferenceDate))
		)
	;

	RETURN @Result;

END

GO

