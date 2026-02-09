CREATE PROCEDURE [Beta_usp_Add_Previous_Year_Goal_ForUser]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/27/2021
	-- Description	: add previous year goal for user by default	
	-- =============================================	
AS
BEGIN
    
	BEGIN TRY
	
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;
		
		
		INSERT INTO UserPerformanceGoals(UserID,GoalStartDate,GoalEndDate,GoalDuration,SubmissionGoal,InterviewGoal,StartGoal,GPGoal,CreatedBy,CreatedDate,ModifiedBy,ModifiedDate) 
		SELECT UP.UserID
			,DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0)
			,DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1) 
			,UP.GoalDuration
			,UP.SubmissionGoal
			,UP.InterviewGoal
			,UP.StartGoal
			,UP.GPGoal
			,55
			,GETDATE()
			,55
			,GETDATE()			
		FROM UserPerformanceGoals up WITH(NOLOCK) 
		INNER JOIN usermaster UM WITH(NOLOCK) ON 
			up.UserID=um.userID
		WHERE UM.IsActive=1 AND datepart(year,GoalStartDate)=datepart(year,DATEADD(year,-1,GETDATE()))
		AND um.userID NOT IN(select userID FROM UserPerformanceGoals WITH(NOLOCK)
			 WHERE datepart(year,GoalStartDate)=datepart(year,GETDATE()))
			 		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		IF (@@ERROR<>0)
		BEGIN 
			EXEC uspErrorHandling
		End	
	END CATCH;
END

GO

