

CREATE PROCEDURE [usp_IU_UserRepliedWith]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 04-04-2017
-- Description	: Insert or update usp_IU_UserRepliedWith for individual 
/* 
	Parameters	: Exec [usp_IU_UserRepliedWith] .................
*/
-- =============================================
	 @UserRepliedWith UserRepliedWithType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		BEGIN TRANSACTION

		IF  EXISTS (SELECT 1 FROM @UserRepliedWith)
		BEGIN

			INSERT INTO [dbo].[UserRepliedWith]
					   ([UserID]
					   ,UserSurveyQuestionID
					   ,UserSurveyOfferedAnswerID
					   ,ReviewPeriodID
					   )
			SELECT UserID
					   ,UserSurveyQuestionID
					   ,UserSurveyOfferedAnswerID
					   ,ReviewPeriodID				   
					FROM @UserRepliedWith

		END

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		IF @@ERROR <> 0
			ROLLBACK TRANSACTION
			EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

