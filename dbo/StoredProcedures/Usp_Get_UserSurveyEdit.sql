
CREATE PROCEDURE [Usp_Get_UserSurveyEdit] 
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 05-04-2017
-- Description	: For Get User Survey For Display SurveyDetails
-- Parameters	: Exec [Usp_Get_UserSurveyEdit] 
-- =============================================

	@UserID int = NULL
	--,@PageSize int = Null

AS	
BEGIN
BEGIN TRY
            SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
            SET NOCOUNT ON;

	SELECT UR.[UserRepliedWithID]
		,UR.[UserID]
		,UR.[UserSurveyQuestionID]
		,UR.[UserSurveyOfferedAnswerID]
		,UR.[RepliedDate]
		,UR.[ReviewPeriodID]
		,Cast(USOA.UserOfferedAnswerText as decimal) AS TotalScore
	 FROM [dbo].[UserRepliedWith] UR WITH(NOLOCK)
		  INNER JOIN UserSurveyOfferedAnswer USOA WITH(NOLOCK) ON UR.UserSurveyOfferedAnswerID = USOA.UserSurveyOfferedAnswerID
		  
	    Where	[UserID] = @UserID
		AND ReviewPeriodID in 
			(	SELECT ReviewPeriodID FROM SurveyReviewPeriod WITH(NOLOCK)
				WHERE CAST(GETDATE() AS DATE)BETWEEN CAST(STARTDATE AS DATE) AND CAST(ENDDATE AS DATE)
			)
			
	 SET NOCOUNT OFF;
      END TRY

      BEGIN CATCH
            EXEC uspErrorHandling
      END CATCH;
END

GO

