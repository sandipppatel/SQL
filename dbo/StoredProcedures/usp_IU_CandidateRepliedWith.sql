


CREATE PROCEDURE [usp_IU_CandidateRepliedWith]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 23-01-2017
-- Description	: Insert or update usp_IU_CandidateRepliedWith for individual 
/* 
	Parameters	: Exec [usp_IU_CandidateRepliedWith] .................
*/
-- =============================================
	 @CandidateRepliedWith CandidateRepliedWithType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		BEGIN TRANSACTION

		IF  EXISTS (SELECT 1 FROM @CandidateRepliedWith)
		BEGIN

			INSERT INTO [dbo].[CandidateRepliedWith]
					   ([CandidateID]
					   ,[SurveyQuestionID]
					   ,[SurveyOfferedAnswerID]
					   ,[RepliedWithOtherText]
					   ,[UserID]
					   )
			SELECT CandidateID
					   ,SurveyQuestionID
					   ,SurveyOfferedAnswerID
					   ,RepliedWithOtherText
					   ,UserID
					FROM @CandidateRepliedWith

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

