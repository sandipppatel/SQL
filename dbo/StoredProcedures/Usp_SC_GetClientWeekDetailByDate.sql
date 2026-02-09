


CREATE PROCEDURE [Usp_SC_GetClientWeekDetailByDate] 
--=============================================
--Author		: SUNIL PATEL 
--Create date	: 28th Nov 2022
--Description	: Get Week detail passing Date
--Parameters	: EXEC [dbo].Usp_SC_GetClientWeekDetailByDate 5,'2019-01-01'
--=============================================
(
 @ClientID INT = 0,
 @DT DATETIME = NULL
 )
AS
     BEGIN
	BEGIN TRY

         DECLARE @SNo INT= 0, @ENo INT= 6, @DayName VARCHAR(15)= '', @Year INT = YEAR (@DT) ;
         SET @DayName =
         (
             SELECT DayName
             FROM DBO.UDF_SC_GetClientStartWeekDays(@ClientID)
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
                  WHERE  CAST(@DT as DATE) between CAST(StartDate as DATE) and  CAST(EndDate as DATE)
			   )
             
                     SELECT --SrNo,
                            --WeekDates,
                            QBTWeekNo--,
                            --WeekName,
					   --@DT as [DATE]
                     FROM CTE2

	   END TRY
	   BEGIN CATCH
		  EXEC uspErrorHandling
	   END CATCH
     END;

GO

