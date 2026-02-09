

CREATE PROCEDURE [Beta_usp_IU_SurveySubOfferedAnswer]
-- =============================================
-- Author :Sweta Rana
-- Create date	: 4-6-2019
-- Description	: Insert or update SurveySubOfferedAnswer for individual 
/* 
	Parameters	: Exec [Usp_IU_SurveyOfferedAnswer] .....
					 
*/
-- =============================================
	 @SurveySubOfferedAnswerID INT = 0
	,@SurveyOfferedAnswerID INT  = 0
	,@SurveyInputTypeID INT  = 0
	,@SubOfferedAnswerText VARCHAR(1000) = NULL
	,@CreatedAndModifiedBy INT  = 0
	,@CompanyID TINYINT=NULL 

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@SubOfferedAnswerText <> ''
			AND @SubOfferedAnswerText is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SurveySubOfferAnswer WITH (NOLOCK)
						WHERE SurveySubOfferAnswerID = @SurveySubOfferedAnswerID AND SurveyOfferAnswerID  = @SurveyOfferedAnswerID
						)
					)
			BEGIN
				INSERT INTO [dbo].SurveySubOfferAnswer (SurveyOfferAnswerID, SurveyInputTypeID,SurveySubOfferAnswerText, CreatedBy, CreatedDate,CompanyID)
				VALUES (@SurveyOfferedAnswerID,@SurveyInputTypeID,RTRIM(LTRIM(@SubOfferedAnswerText)), @CreatedAndModifiedBy, GETDATE(),@CompanyID)

				SET @ID = IDENT_CURRENT('SurveySubOfferAnswer')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SurveySubOfferAnswer
				SET SurveySubOfferAnswerText = RTRIM(LTRIM(@SubOfferedAnswerText)),
					SurveyInputTypeID=@SurveyInputTypeID,
					SurveyOfferAnswerID=@SurveyOfferedAnswerID,
					ModifiedBy = @CreatedAndModifiedBy,
					ModifiedDate = GETDATE() 
					,CompanyID=@CompanyID
				WHERE SurveyOfferAnswerID = @SurveySubOfferedAnswerID AND SurveyOfferAnswerID  = @SurveyOfferedAnswerID

				SET @ID = @SurveySubOfferedAnswerID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

