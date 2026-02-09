
CREATE FUNCTION [dbo].[Udf_Calculate_UserPerfromance_Goal]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 28/7/2020
-- Description: User Performance Goal Calculation
-- Update History: 
    -- Remove 14 roleID, due to not set goal for 14 roleId, Updated by Sandip, sweta & hareshbhai on 20/Jan/2021.
-- =============================================
(@Startdate     DATETIME,
 @EndDate       DATETIME,
 @RoleID        INT,
 @DateOfJoining DATETIME)
RETURNS DECIMAL(5,1)
AS
     BEGIN
         DECLARE @NumberofWeeks INT= 0;
         DECLARE @Goal DECIMAL(5,2)= 0.00;
         DECLARE @NumberofGoalsPerWeek INT= 0.00;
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
                                          THEN 6
                                          WHEN @RoleID = 36
                                          THEN 8
                                          WHEN @RoleID IN(35, 13)
                                          THEN 10
                                      END);
         IF((@StartDate > @GoalStartDate)
            OR (@EndDate > @GoalStartDate))
             BEGIN
                 IF(@StartDate > @GoalStartDate)
                     BEGIN
                         SET @DaysDiff = DATEDIFF(DAY, @StartDate, @EndDate);
                         SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);
					IF(@NumberOfDays >=5.00)
					   BEGIN
						  SET @NumberofWeeks = @NumberOfDays / 5.00;
						  SET @NumberOfMonths = CASE WHEN (@NumberofWeeks / 4.00) > 12 THEN 12 ELSE(@NumberofWeeks / 4.00) END ;
						  SET @Goal = (CASE
                                          WHEN @NumberofWeeks >= 4
                                          THEN(@NumberOfMonths * @NumberofGoalsPerWeek * 4)
                                          ELSE(@NumberofWeeks * @NumberofGoalsPerWeek)
                                      END);
					   END
					   ELSE
						  BEGIN 
							 SET @Goal=(CASE
                                          WHEN @RoleID = 8
                                          THEN Convert(decimal(5,1),1.2)
                                          WHEN @RoleID = 36
                                          THEN  Convert(decimal(5,1),1.6)
                                          WHEN @RoleID IN(35, 13)
                                          THEN Convert(decimal(5,1),2.0)
                                      END) * Convert(decimal(5,1),  @NumberOfDays)
							 
						  END


                     END;
                 ELSE
                     BEGIN
                         SET @DaysDiff = DATEDIFF(DAY, @GoalStartDate, @EndDate);
                         SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@GoalStartDate, @EndDate);

					IF(@NumberOfDays >=5.00)
					BEGIN
					   SET @NumberofWeeks = @NumberOfDays / 5.00;
					   SET @NumberOfMonths = CASE WHEN (@NumberofWeeks / 4.00) > 12 THEN 12 ELSE(@NumberofWeeks / 4.00) END ;
					   SET @Goal = (CASE
                                          WHEN @NumberofWeeks > 4
                                          THEN(@NumberOfMonths * @NumberofGoalsPerWeek * 4)
                                          ELSE(@NumberofWeeks * @NumberofGoalsPerWeek)
                                      END);
				    END
				    ELSE
					   BEGIN
						 SET @Goal=(CASE
                                          WHEN @RoleID = 8
                                          THEN Convert(decimal(5,2),1.2)
                                          WHEN @RoleID = 36
                                          THEN  Convert(decimal(5,2),1.6)
                                          WHEN @RoleID IN(35, 13)
                                          THEN Convert(decimal(5,2),2.0)
                                      END)* Convert(decimal(5,1),  @NumberOfDays)
					   END
                     END;
             END;
         ELSE
             BEGIN
                 SET @Goal = 0.0;
             END;
         RETURN  Convert(decimal(5,1),@Goal);
     END;

GO

