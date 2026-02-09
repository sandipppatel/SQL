

CREATE FUNCTION [dbo].[UDF_SC_GetLastWeekdayInMonth] (@DayOfWeek INT
, @ReferenceDate DATETIME2)
/*
=============================================
Author:         Sunil Patel
Create date:    20th May 2022
Reference:      Sqlshack (Degen, Andreas)
Description:    Returns the last occurence of a given weekday in a month

Parameters:
    
    @DayOfWeek INT: The day of week you search for; see remarks for supported values
    @ReferenceDate DATETIME2: The reference date used as basis for the calculation

Return value:
    
    @Result DATETIME2: The last occurence of a given weekday in a month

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

    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (0, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (1, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (2, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (3, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (4, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (5, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (6, GETDATE())
    SELECT [DateTimeUtil].[UDF_SC_GetLastWeekdayInMonth] (7, GETDATE())

Change log:
    
=============================================
*/

RETURNS DATE
AS
BEGIN
	DECLARE @Result DATE = NULL
	;

	-- support of .NET values
	IF @DayOfWeek = 0
	BEGIN
		SET @DayOfWeek = 7;
	END;

	DECLARE @FirstOfWeekday DATETIME2 = DATEADD(DAY, @DayOfWeek - 1, 0)
	;

	SELECT
		@Result =
		DATEADD(
		DAY
		, DATEDIFF(
		DAY
		, @FirstOfWeekday
		, DATEADD(
		MONTH
		, DATEDIFF(
		MONTH
		, 0
		, @ReferenceDate
		)
		, DATEADD(
		DAY
		, -1
		, DATEADD(
		MONTH
		, 1
		, 0
		)
		)
		)
		) / 7 * 7
		, @FirstOfWeekday
		)
	;

	RETURN @Result;

END

GO

