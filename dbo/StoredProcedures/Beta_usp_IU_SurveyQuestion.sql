


CREATE PROCEDURE [Beta_usp_IU_SurveyQuestion]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update SurveyQuestion for individual 
/* 
	Parameters	: Exec [Usp_IU_SurveyQuestion] .....

	--Modified By : Sweta Rana --11-9-2019
	-- Add new Field @IsAttachment (For OnBoarding Survey)
					 
*/
-- =============================================
	 @SurveyQuestionID INT = 0
	,@SurveyInputTypeID INT  = 0
	,@QuestionText VARCHAR(1000) = NULL
	,@CreatedAndModifiedBy INT  = 0
	,@ActionID int  = 0 
	,@CompanyID TINYINT=NULL
	,@IsAttachment BIT =NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@QuestionText <> ''
			AND @QuestionText is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SurveyQuestion WITH (NOLOCK)
						WHERE SurveyQuestionID = @SurveyQuestionID  
						)
					)
			BEGIN
				INSERT INTO [dbo].SurveyQuestion (QuestionText, SurveyInputTypeID, CreatedBy, CreatedDate,CompanyID,IsAttachment)
				VALUES (RTRIM(LTRIM(@QuestionText)), @SurveyInputTypeID, @CreatedAndModifiedBy, GETDATE(),@CompanyID,@IsAttachment)

				SET @ID = IDENT_CURRENT('SurveyQuestion')
				
			END
			ELSE
			BEGIN
				UPDATE [dbo].SurveyQuestion
				SET QuestionText = RTRIM(LTRIM(@QuestionText)),
					ModifiedBy = @CreatedAndModifiedBy,
					ModifiedDate = GETDATE(),
					SurveyInputTypeID = @SurveyInputTypeID 
					,CompanyID=@CompanyID
					,IsAttachment=@IsAttachment 
				WHERE  SurveyQuestionID  = @SurveyQuestionID

				SET @ID = @SurveyQuestionID
			END
		END

		IF @ID > 0 
			BEGIN
				IF (
					NOT EXISTS (
						SELECT 1
						FROM SurveyQuestionAction WITH (NOLOCK)
						WHERE SurveyQuestionID = @ID  and ActionID = @ActionID
						)
					)
					BEGIN					
						INSERT INTO [dbo].SurveyQuestionAction (ActionID,SurveyQuestionID ,CompanyID)
								VALUES(@ActionID, @ID,@CompanyID)
					END
					ELSE
					BEGIN 
						UPDATE [dbo].SurveyQuestionAction SET ActionID = @ActionID, 
						SurveyQuestionID = @SurveyQuestionID 
						,CompanyID=@CompanyID
						WHERE SurveyQuestionID = @ID  and ActionID = @ActionID 
					END 
			END 

		SELECT @ID
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

