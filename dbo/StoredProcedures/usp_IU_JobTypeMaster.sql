CREATE PROCEDURE [usp_IU_JobTypeMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update JobTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_JobTypeMaster] 
					@JobTypeID=1
					,@JobTypeText=N'Contract'
*/
-- =============================================
@JobTypeID INT = 0
,@JobTypeText VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@JobTypeText <> ''
				AND @JobTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM JobTypeMaster WITH (NOLOCK)
						WHERE JobTypeID = @JobTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].JobTypeMaster (JobTypeText)
				VALUES (@JobTypeText)

				SET @ID = IDENT_CURRENT('JobTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].JobTypeMaster
				SET JobTypeText = @JobTypeText
				WHERE JobTypeID = @JobTypeID

				SET @ID = @JobTypeID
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

