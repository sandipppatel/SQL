CREATE PROCEDURE [usp_IU_InterviewResultMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update InterviewResultMaster for individual 
/*
	Parameters	: Exec [Usp_IU_InterviewResultMaster] 
					@InterviewResultID=1
					,@InterviewResultText=Pending
*/
-- =============================================
	@InterviewResultID INT = 0
	,@InterviewResultText VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@InterviewResultText <> ''
				AND @InterviewResultText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM InterviewResultMaster WITH (NOLOCK)
						WHERE InterviewResultID = @InterviewResultID
						)
					)
			BEGIN
				INSERT INTO [dbo].InterviewResultMaster (InterviewResultText)
				VALUES (@InterviewResultText)

				SET @ID = IDENT_CURRENT('InterviewResultMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].InterviewResultMaster
				SET InterviewResultText = @InterviewResultText
				WHERE InterviewResultID = @InterviewResultID

				SET @ID = @InterviewResultID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

