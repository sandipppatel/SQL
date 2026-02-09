

CREATE PROCEDURE [Beta_usp_IU_InterviewResultMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update InterviewResultMaster for individual 
/*
	Parameters	: Exec [Usp_IU_InterviewResultMaster] 
					@InterviewResultID=1
					,@InterviewResultText=Pending
*/
-- =============================================
	@InterviewResultID INT = 0
	,@InterviewResultText VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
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
				INSERT INTO [dbo].InterviewResultMaster (InterviewResultText,CompanyID )
				VALUES (@InterviewResultText,@CompanyID )

				SET @ID = IDENT_CURRENT('InterviewResultMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].InterviewResultMaster
					SET InterviewResultText = @InterviewResultText
						,CompanyID=@CompanyID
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

