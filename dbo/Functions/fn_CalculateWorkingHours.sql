--SELECT * FROM dbo.fn_CalculateWorkingHours('2024-02-12 10:38:03.000', '2024-02-13 18:00:00.000')
--Drop function [fn_CalculateWorkingHours]
CREATE FUNCTION [dbo].[fn_CalculateWorkingHours] (@StartDate datetime, @EndDate datetime)
RETURNS @WorkingHours TABLE (TotalHours decimal(10, 2), TotalMinutes int)
AS
BEGIN
  DECLARE @TotalMinutes int = 0;
  DECLARE @CurrentDate datetime = @StartDate;

  WHILE @CurrentDate < @EndDate
  BEGIN
    -- Check if current date is a weekday (Monday to Friday)
    IF DATEPART(dw, @CurrentDate) NOT IN (1, 7)
    BEGIN
      -- Calculate start and end of the working hours for the current day
      DECLARE @WorkStart datetime = CAST(CONVERT(date, @CurrentDate) AS datetime) + '09:00:00';
      DECLARE @WorkEnd datetime = CAST(CONVERT(date, @CurrentDate) AS datetime) + '18:00:00';
      
      -- Adjust start and end times if they fall outside the office hours
      SET @WorkStart = CASE WHEN @WorkStart < @StartDate THEN @StartDate ELSE @WorkStart END;
      SET @WorkEnd = CASE WHEN @WorkEnd > @EndDate THEN @EndDate ELSE @WorkEnd END;

      -- Add the working minutes for the current day
      SET @TotalMinutes += DATEDIFF(minute, @WorkStart, @WorkEnd);
    END;

    -- Move to the next day
    SET @CurrentDate = DATEADD(day, 1, CAST(@CurrentDate AS date));
  END;

  -- Calculate total hours and minutes
  DECLARE @TotalHours decimal(10, 2) = @TotalMinutes / 60.0;
  SET @TotalMinutes = @TotalMinutes % 60;

  -- Insert the calculated values into the table variable
  INSERT INTO @WorkingHours (TotalHours, TotalMinutes)
  VALUES (@TotalHours, @TotalMinutes);

  -- Return the table variable
  RETURN;
END;

GO

