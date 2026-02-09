CREATE FUNCTION [dbo].[Udf_Calculate_UserPerfromance_GP_Goal]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 28/7/2020
-- Description: User Performance Goal Calculation
-- =============================================
(@Startdate     DATETIME,
@EndDate       DATETIME,
@RoleID        INT,
@DateOfJoining DATETIME)
RETURNS INT
AS
     BEGIN
         DECLARE @NumberofWeeks INT= 0;
         DECLARE @Goal DECIMAL= 0.0;
         DECLARE @NumberofGoalsPerWeek INT= 0;
         DECLARE @StartAfterMonths INT= 0;
         DECLARE @GoalStartDate DATETIME= NULL;
         DECLARE @DaysDiff INT= 0;
         DECLARE @NumberOfMonths DECIMAL= 0.0;
         DECLARE @NumberOfDays DECIMAL= 0.0;


         --SET THE GoalStartDate
         SET @StartAfterMonths = (CASE
                                      WHEN @RoleID IN(36, 8)
                                      THEN 3
                                      ELSE 2
                                  END);
         SET @GoalStartDate =
         (
             SELECT DATEADD(MONTH, @StartAfterMonths, CAST(@DateOfJoining AS DATE))
         );
         SET @NumberofGoalsPerWeek = (CASE
                                          WHEN @RoleID = 8
                                          THEN 2
                                          WHEN @RoleID = 36
                                          THEN 1.5
								  WHEN @RoleID = 35
								  THEN 2.5
                                          WHEN @RoleID IN(14,13)
                                          THEN 3
                                      END);
         IF((@StartDate > @GoalStartDate)
            OR (@EndDate > @GoalStartDate))
             BEGIN
                 IF(@StartDate > @GoalStartDate)
                     BEGIN
                         SET @DaysDiff = DATEDIFF(DAY, @StartDate, @EndDate);
                         SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);
					IF(@NumberOfDays >=5)
					BEGIN
					   SET @NumberofWeeks = @NumberOfDays / 5.00;
					   SET @NumberOfMonths = @NumberofWeeks / 4.00
					   SET @Goal = (CASE
                                          WHEN @NumberofWeeks >= 4
                                          THEN(@NumberOfMonths * @NumberofGoalsPerWeek * 4)
                                          ELSE(@NumberofWeeks * @NumberofGoalsPerWeek)
                                      END);
				    END
				    ELSE
					   BEGIN
						  SET @Goal=1
					   END
                     END;
                 ELSE
                     BEGIN
                         SET @DaysDiff = DATEDIFF(DAY, @GoalStartDate, @EndDate);
                         SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@GoalStartDate, @EndDate);
					IF(@NumberOfDays >=5)
					BEGIN
					   SET @NumberofWeeks = @NumberOfDays / 5.00;
					   SET @NumberOfMonths = @NumberofWeeks / 4.00;
					   SET @Goal = (CASE
                                          WHEN @NumberofWeeks > 4
                                          THEN(@NumberOfMonths * @NumberofGoalsPerWeek * 4)
                                          ELSE(@NumberofWeeks * @NumberofGoalsPerWeek)
                                      END);
				    END
				    ELSE
					   BEGIN
						  SET @Goal=0
					   END
                     END;
             END;
         ELSE
             BEGIN
                 SET @Goal = 1;
             END;
         RETURN @Goal;
     END;

GO

