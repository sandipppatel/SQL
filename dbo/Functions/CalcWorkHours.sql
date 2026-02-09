CREATE FUNCTION [dbo].[CalcWorkHours] (
 @start_date DATETIME,
 @end_date DATETIME) 
RETURNS INT
AS
BEGIN

DECLARE @days INT
declare @openTime int = 8
declare @closeTime int = 17
DECLARE @Hours INT = 0

SELECT @days = DATEDIFF(DAY, CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME), CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME)) + 1

;WITH CTE_ALL_DAYS AS (
    SELECT TOP (@days) 
        DATEADD(DAY, rn, CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME)) AS dt
    FROM (
        SELECT ROW_NUMBER() OVER(ORDER BY (SELECT 1)) - 1 AS rn
        FROM master.sys.all_columns AS a
        CROSS JOIN master.sys.all_columns AS b
        ) AS tally
)

  
SELECT @Hours = SUM(
		  CASE
			 WHEN dt = CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME) and CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME) <> CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME) THEN 
				CASE 
				    WHEN DATEDIFF(HOUR, @start_date, DATEADD(HOUR, @closeTime, CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME))) > 9 THEN 9
				    WHEN DATEDIFF(HOUR, @start_date, DATEADD(HOUR, @closeTime, CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME))) > 0 THEN DATEDIFF(HOUR, @start_date, DATEADD(HOUR, @closeTime, CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME))) 
				    ELSE 0 
				END
			 WHEN dt = CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME) and CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME) <> CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME) THEN 
				CASE 
				    WHEN DATEDIFF(HOUR, DATEADD(HOUR, @openTime , CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME)), @end_date) > 9 THEN 9
				    WHEN DATEDIFF(HOUR, DATEADD(HOUR, @openTime, CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME)), @end_date) > 0 THEN DATEDIFF(HOUR, DATEADD(HOUR, @openTime, CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME)), @end_date) 
				    ELSE 0 
				END 
			 WHEN CAST(FLOOR(CAST(@start_date AS FLOAT)) AS DATETIME) = CAST(FLOOR(CAST(@end_date AS FLOAT)) AS DATETIME) THEN 
				DATEDIFF(HOUR, @start_date, @end_date)
			       
		  END
	   )
    FROM CTE_ALL_DAYS

    Return @Hours

END

GO

