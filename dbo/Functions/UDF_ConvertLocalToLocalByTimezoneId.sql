/*
=============================================
Author:         Suchit Khunt 
Create date:    25-03-2021
Reference:      Sqlshack (Degen, Andreas)
Description:    Converts the given date to UTC applying the given timezone

Parameters:
    
    @OriginalTimezoneId INT: The unique ID of your original timezone (supported timezone IDs see table "DateTimeUtil.Timezone" column "Id")
    @TargetTimezoneId INT: The unique ID of your target timezone (supported timezone IDs see table "DateTimeUtil.Timezone" column "Id")
    @LocalDate DATETIME2: The datetime value in your original timezone which you want to convert to the corresponding datetime value in your target timezone

Return value:
    
    @Result DATETIME2: The converted datetime value in your target timezone

Remarks:


Samples:

    SELECT [DBO].[UDF_ConvertLocalToLocalByTimezoneId] (38, 46, GETDATE())
    SELECT [DBO].[UDF_ConvertLocalToLocalByTimezoneId] (38, 46, '2014-03-30 01:55:00')
    SELECT [DBO].[UDF_ConvertLocalToLocalByTimezoneId] (38, 46, '2014-03-30 03:05:00')
    SELECT [DBO].[UDF_ConvertLocalToLocalByTimezoneId] (38, 46, '2014-10-26 02:05:00')
    SELECT [DBO].[UDF_ConvertLocalToLocalByTimezoneId] (38, 46, '2014-10-26 03:05:00')

Change log:
    
=============================================
*/
CREATE FUNCTION [dbo].[UDF_ConvertLocalToLocalByTimezoneId]
 (@OriginalTimezoneId INT
, @TargetTimezoneId INT
, @LocalDate DATETIME2)
RETURNS DATETIME2
AS
BEGIN
	DECLARE @Result DATETIME2 = NULL
	;

	SELECT
		@Result = [DBO].[UDF_ConvertUtcToLocalByTimezoneId](
		@TargetTimezoneId
		, [DBO].[UDF_ConvertLocalToUtcByTimezoneId](
		@OriginalTimezoneId
		, @LocalDate
		)
		);

	RETURN @Result;

END

GO

