CREATE PROCEDURE [Beta_usp_Get_UserPerformanceGoals]  
-- Author  : SWETA  
-- Create date : 30-03-2021  
-- Description : Get list of User performance goals for each user  
--EXEC Beta_usp_GetAll_UserPerformanceGoals 1,10,90,0  
-- =============================================  
@UserID INT =0,  
@UserGoalsID INT =0,  
@CompanyID TINYINT=1  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   
   
    
   SELECT UserGoalID as UserGoalsID  
      ,UM.UserID as UserID  
      ,UM.DisplayUserName as UserName  
      ,GoalStartDate=CONVERT(VARCHAR(12),GoalStartDate,101)  
      ,GoalEndDate=CONVERT(VARCHAR(12),GoalEndDate,101)  
      ,GoalDuration as GoalDuration  
      ,CAST(SubmissionGoal as varchar) as SubmissionGoal  
      ,CAST(InterviewGoal as varchar) as InterviewGoal  
      ,CAST(StartGoal as varchar) as StartGoal  
      ,CAST(GPGoal as varchar) as GPGoal  
      ,CreatedBy  
      ,UG.CreatedDate  
      FROM UserPerformanceGoals UG WITH(NOLOCK)  
     INNER JOIN UserMaster UM WITH(NOLOCK)  ON UG.UserID=UM.UserID  
     WHERE   
     UG.UserID=@UserID AND UG.UserGoalID=@UserGoalsID AND UG.CompanyID=@CompanyID  
   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

