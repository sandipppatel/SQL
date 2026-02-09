


CREATE FUNCTION [dbo].[UDF_GetWeeknoByClientDate]
 /*
    CREATED BY	 : SANDIP PATEL
    CREATED ON	 : 11/03/2019
    DESC		 : Get the Weekno of Client wise weekend and with passing date.
 */
(
 @ClientID INT = 0,
 @DT DATETIME = NULL --'1/4/2019 0:00'
)
RETURNS INT
AS
BEGIN
    
         DECLARE @SNo INT= 0, @ENo INT= 6, @DayName VARCHAR(15)= '', @Year INT = YEAR (@DT), @RtnWeekNo int = 0 ;
         SET @DayName =
         (
             SELECT DayName
             FROM DBO.UDF_GetClientStartWeekDays(@ClientID)
             WHERE ID = 1
         );
         IF 'Saturday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo - 2,
                        @ENo = @ENo - 2;
             END;
         ELSE
         IF 'Sunday' = @DayName  -- @DayName
             BEGIN
                 SELECT @SNo = @SNo - 1,
                        @ENo = @ENo - 1;
             END;
         ELSE
         IF 'Monday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo,
                        @ENo = @ENo;
             END;
         ELSE
         IF 'Tuesday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo + 1,
                        @ENo = @ENo + 1;
             END;
         ELSE
         IF 'Wednesday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo + 2,
                        @ENo = @ENo + 2;
             END;
         ELSE
         IF 'Thursday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo + 3,
                        @ENo = @ENo + 3;
             END;
         ELSE
         IF 'Friday' = @DayName
             BEGIN
                 SELECT @SNo = @SNo + 4,
                        @ENo = @ENo + 4;
             END

                 --SELECT @DayName
                 ;;;;;; 
         WITH CTE
              AS (SELECT DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, +STR(@Year)+'-01-01')), @SNo) AS StartDate,
                         DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@Year)+'-01-01')), @ENo) AS EndDate
                  FROM
                  (
                      SELECT DISTINCT
                             number
                      FROM master.dbo.spt_values
                      WHERE name IS NULL
                  ) n
                  WHERE DATEADD(wk, number, STR(@Year)+'-01-01') <= STR(@Year)+'-12-31'),
              CTE2
              AS (SELECT SrNo = ROW_NUMBER() OVER(ORDER BY StartDate),
                         CONVERT( VARCHAR(6), StartDate, 107)+SPACE(1)+'-'+SPACE(1)+CONVERT(VARCHAR(6), EndDate, 107) WeekDates,
                         CAST(LTRIM(STR(CASE
                                            WHEN 7-DATEPART(dw, DATEADD(dd, 1, DATEADD(yy, DATEDIFF(yy, 0, StartDate), 0))) < 2
                                            THEN DATEPART(wk, StartDate)
                                            ELSE DATEPART(wk, StartDate)
                                        END)) AS    INT) AS QBTWeekNo,
                         LTRIM(STR(YEAR(StartDate)))+'-'+UPPER(CAST(DATENAME(mm, StartDate) AS   VARCHAR(3)))+'-'+LTRIM(STR(CASE
                                                                                                                                WHEN 7-DATEPART(dw, DATEADD(dd, 1, DATEADD(yy, DATEDIFF(yy, 0, StartDate), 0))) < 2
                                                                                                                                THEN DATEPART(wk, StartDate)
                                                                                                                                ELSE DATEPART(wk, StartDate)
                                                                                                                            END)) AS WeekName, YEAR(StartDate) [Year]
                  FROM CTE
                  WHERE  CAST(@DT as DATE) between CAST(StartDate as DATE) and  CAST(EndDate as DATE)
			   )
             
                     SELECT @RtnWeekNo = QBTWeekNo
                     FROM CTE2

				 RETURN @RtnWeekNo;

    END

GO

