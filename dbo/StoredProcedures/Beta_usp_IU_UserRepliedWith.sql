

CREATE PROCEDURE [Beta_usp_IU_UserRepliedWith]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 04-04-2017
-- Description	: Insert or update user survey for individual 
-- =============================================
@CompanyID TINYINT=NULL
,@UserRepliedWith UserRepliedWithType READONLY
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
					,CompanyID
					)
				SELECT UserID
					,UserSurveyQuestionID
					,UserSurveyOfferedAnswerID
					,ReviewPeriodID				   
					,@CompanyID
				FROM @UserRepliedWith
			END
		COMMIT TRANSACTION
		SELECT 1
	END TRY
	BEGIN CATCH
		IF @@ERROR <> 0
			ROLLBACK TRANSACTION
			EXEC dbo.Usperrorhandling
			SELECT 0
	END CATCH;
END

GO

