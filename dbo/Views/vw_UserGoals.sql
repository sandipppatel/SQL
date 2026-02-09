--DROP VIEW [Beta_vw_User_Goals]
-- Revision Log
-- Anthony Mallgren	2022-11-09	Copied from SourcePros.
CREATE VIEW [dbo].[vw_UserGoals]
AS
SELECT UPG.UserID 
	,SubmissionGoal=CASE WHEN GoalDuration=1 THEN CAST(ISNULL(SubmissionGoal,0) as decimal(8,2))  
				WHEN GoalDuration=2 THEN
					CAST(ISNULL(SubmissionGoal/5.0,0) AS DECIMAL(8,2)) 
				WHEN GoalDuration=3 THEN
					CAST(ISNULL(SubmissionGoal/20.0,0) AS DECIMAL(8,2)) 
				END
			,HiresGoal=CASE WHEN GoalDuration=1 THEN 
					CAST(ISNULL(StartGoal,0) AS DECIMAL(8,2))  
				WHEN GoalDuration=2 THEN
					CAST(ISNULL(StartGoal/5.0,0) AS DECIMAL(8,2)) 
				WHEN GoalDuration=3 THEN
					CAST(ISNULL(StartGoal/20.0,0) AS DECIMAL(8,2)) 
				END
            ,InterviewGoal=CASE WHEN GoalDuration=1 THEN 
					CAST(ISNULL(InterviewGoal,0) AS DECIMAL(8,2))  
				WHEN GoalDuration=2 THEN
					CAST(ISNULL(InterviewGoal/5.0,0) AS DECIMAL(8,2)) 
				WHEN GoalDuration=3 THEN
					CAST(ISNULL(InterviewGoal/20.0,0) AS DECIMAL(8,2))  
				END  
			,GPGoal=CASE WHEN GoalDuration=1 THEN 
					CAST(ISNULL(GPGoal,0) AS DECIMAL(8,2))  
				WHEN GoalDuration=2 THEN
					CAST(ISNULL(GPGoal/5.0,0) AS DECIMAL(8,2)) 
				WHEN GoalDuration=3 THEN
					CAST(ISNULL(GPGoal/20.0,0) AS DECIMAL(8,2)) 
				END   
			,UPG.GoalStartDate 
			,UPG.GoalEndDate
FROM  UserPerformanceGoals UPG WITH (NOLOCK)

GO

