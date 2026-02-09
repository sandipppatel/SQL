
CREATE PROCEDURE [Beta_Usp_Report_GoalVsAchievement_Export] 
--===========================================================
--Author		: Sweta Rana
--Updated On	: 10 Aug 2022
--Description	: Get detail of Goal Vs Achievement...
--Paramters  EXEC Beta_Usp_Report_GoalVsAchievement_Export '2021-01-01','2021-12-31',3,2021,0,1
--===========================================================
--DECLARE  
@StartDate DATETIME = NULL,
@EndDate DATETIME = NULL,
@Type INT=1,
@Year INT=0,
@UserID INT =0,
@CompanyID TINYINT = 1
AS
BEGIN
    BEGIN TRY
		SET NOCOUNT ON;

	IF(@Type=1)
	BEGIN
		EXEC Beta_Usp_Report_GoalVsAchievement_MonthWise @StartDate,@EndDate,@Type,@Year,@UserID,@CompanyID
	
	END

ELSE IF(@Type=2)
	BEGIN
		EXEC Beta_Usp_Report_GoalVsAchievement_QuaterWise @StartDate,@EndDate,@Type,@Year,@UserID,@CompanyID
	END

IF(@Type=3)
	BEGIN
		EXEC Beta_Usp_Report_GoalVsAchievement_YearWise @StartDate,@EndDate,@Type,@Year,@UserID,@CompanyID

	END

SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

