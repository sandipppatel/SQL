

CREATE PROCEDURE [Beta_usp_IU_SurveyInputTypes]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update SurveyInputTypes for individual 
/* 
	Parameters	: Exec [Usp_IU_SurveyInputTypes] 
					@SurveyInputTypeID=1
					,@SurveyInputTypeName=N'Birthday'
*/
-- =============================================
	 @SurveyInputTypeID INT = 0
	,@SurveyInputTypeName VARCHAR(50) = NULL
	,@CompanyID TINYINT=NULL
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
				INSERT INTO [dbo].SurveyInputTypes (SurveyInputTypeName,CompanyID)
				VALUES (RTRIM(LTRIM(@SurveyInputTypeName)),@CompanyID)

				SET @ID = IDENT_CURRENT('SurveyInputTypes')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SurveyInputTypes
				SET SurveyInputTypeName = RTRIM(LTRIM(@SurveyInputTypeName))
				,CompanyID=@CompanyID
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

