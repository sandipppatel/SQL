

CREATE PROCEDURE [Beta_usp_IU_SurveyOfferedAnswer]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update SurveyOfferedAnswer for individual 
/* 
	Parameters	: Exec [Usp_IU_SurveyOfferedAnswer] .....
					 
*/
-- =============================================
	 @SurveyOfferedAnswerID INT = 0
	,@SurveyQuestionID INT  = 0
	,@OfferedAnswerText VARCHAR(1000) = NULL
	,@CreatedAndModifiedBy INT  = 0
	,@CompanyID TINYINT=NULL 

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@OfferedAnswerText <> ''
			AND @OfferedAnswerText is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SurveyOfferedAnswer WITH (NOLOCK)
						WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID AND SurveyQuestionID  = @SurveyQuestionID
						)
					)
			BEGIN
				INSERT INTO [dbo].SurveyOfferedAnswer (OfferedAnswerText, SurveyQuestionID, CreatedBy, CreatedDate,CompanyID)
				VALUES (RTRIM(LTRIM(@OfferedAnswerText)), @SurveyQuestionID, @CreatedAndModifiedBy, GETDATE(),@CompanyID)

				SET @ID = IDENT_CURRENT('SurveyOfferedAnswer')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SurveyOfferedAnswer
				SET OfferedAnswerText = RTRIM(LTRIM(@OfferedAnswerText)),
					ModifiedBy = @CreatedAndModifiedBy,
					ModifiedDate = GETDATE() 
					,CompanyID=@CompanyID
				WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID AND SurveyQuestionID  = @SurveyQuestionID

				SET @ID = @SurveyOfferedAnswerID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

