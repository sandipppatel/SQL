

CREATE FUNCTION [dbo].[UDF_SC_GetClientStartWeekDays]
(@ClientID INT
)
RETURNS @Result TABLE
(ID        INT,
 [DayName] VARCHAR(15)
)
AS
     BEGIN
         DECLARE @TDays TABLE
         (SNo  INT,
          Days VARCHAR(15)
         );
         INSERT INTO @TDays
                SELECT SNo,
                       Days
                FROM
                (
                    SELECT 1 SNo,
                           'Monday' Days
                    UNION
                    SELECT 2,
                           'Tuesday'
                    UNION
                    SELECT 3,
                           'Wednesday'
                    UNION
                    SELECT 4,
                           'Thursday'
                    UNION
                    SELECT 5,
                           'Friday'
                    UNION
                    SELECT 6,
                           'Saturday'
                    UNION
                    SELECT 7,
                           'Sunday'
                ) x;
         DECLARE @TblWeekDay TABLE
         (ID        INT IDENTITY(1, 1),
          [DayName] VARCHAR(20)
         );
         WITH A
              AS (SELECT D.*,
                         C.FinanceClientID as ClientID,
                         c.Weekend
                  FROM @TDAYS D
                       LEFT JOIN FinanceClientMaster C WITH (NOLOCK) ON D.DAYS = C.WEEKEND
                                                                 AND C.FinanceClientID = @ClientID)
              INSERT INTO @TblWeekDay
                     SELECT [Days]
                     FROM A
                     WHERE SNo >
                                 (
                                     SELECT SNo
                                     FROM A
                                     WHERE days = Weekend
                                 )
                                 UNION ALL
                                 SELECT [Days]
                                 FROM A
                                 WHERE SNo <=
                                 (
                                     SELECT SNo
                                     FROM A
                                     WHERE days = Weekend
                                 );
         INSERT INTO @Result
         (ID,
          [DayName]
         )
                SELECT ID,
                       [DayName]
                FROM @TblWeekDay;
         RETURN;
     END;

GO

