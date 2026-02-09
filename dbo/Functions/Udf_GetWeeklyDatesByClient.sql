

CREATE FUNCTION [dbo].[Udf_GetWeeklyDatesByClient] 
--=============================================
--Author		: SANDIP PATEL 
--Create date	: 05-12-2018
--Description	: Get Week Wise Date range by passing Year, ClientIDm and WeekNo
--Parameters	: Select * from [dbo].Udf_GetWeeklyDatesByClient(2017 , 2, 47)
--=============================================
(@Year     INT = 0,
 @ClientID INT = 0,
 @WeekNo   INT = 0)
RETURNS @WeeklyDates TABLE
(SrNo      INT,
 WeekDates VARCHAR(20),
 QBTWeekNo INT,
 WeekName  VARCHAR(20)
)
AS
     BEGIN
         DECLARE @SNo INT= 0, @ENo INT= 6, @DayName VARCHAR(15)= '';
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
                                                                                                                            END)) AS WeekName
                  FROM CTE
                  WHERE YEAR(StartDate) = @Year
			   )
              INSERT INTO @WeeklyDates
              (SrNo,
               WeekDates,
               QBTWeekNo,
               WeekName
              )
                     SELECT SrNo,
                            WeekDates,
                            QBTWeekNo,
                            WeekName
                     FROM CTE2
                     WHERE ((@WeekNo = 1 
				 AND ((QBTWeekNo = 53 and PATINDEX('%' + CAST(@Year-1 AS VARCHAR(4)) + '%',WeekName) >= 1 AND Srno = 1)
						  OR
						  (QBTWeekNo = 1 and PATINDEX('%' + CAST(@Year AS VARCHAR(4)) + '%',WeekName) >= 1 AND Srno = 1)
					   ))
				 OR ((@WeekNo > 1 ) AND QBTWeekNo = @WeekNo))
         RETURN;
     END;

GO

