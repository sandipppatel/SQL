

CREATE PROCEDURE [usp_IU_SurveyInputTypes]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Insert or update SurveyInputTypes for individual 
/* 
	Parameters	: Exec [Usp_IU_SurveyInputTypes] 
					@SurveyInputTypeID=1
					,@SurveyInputTypeName=N'Birthday'
*/
-- =============================================
	 @SurveyInputTypeID INT = 0
	,@SurveyInputTypeName VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@SurveyInputTypeName<>''
			AND @SurveyInputTypeName is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SurveyInputTypes WITH (NOLOCK)
						WHERE SurveyInputTypeID = @SurveyInputTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].SurveyInputTypes (SurveyInputTypeName)
				VALUES (RTRIM(LTRIM(@SurveyInputTypeName)))

				SET @ID = IDENT_CURRENT('SurveyInputTypes')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SurveyInputTypes
				SET SurveyInputTypeName = RTRIM(LTRIM(@SurveyInputTypeName))
				WHERE SurveyInputTypeID = @SurveyInputTypeID

				SET @ID = @SurveyInputTypeID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

