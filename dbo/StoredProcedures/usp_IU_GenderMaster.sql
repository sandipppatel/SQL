CREATE PROCEDURE [usp_IU_GenderMaster]
-- =============================================
-- Author: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update GenderMaster for individual 
/*	
  Parameters	: Exec [Usp_IU_GenderMaster] 
					@GenderID=1
					,@GenderText=N'Male'
*/
-- =============================================
	 @GenderID INT = 0
	,@GenderText VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@GenderText <> ''
				AND @GenderText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM GenderMaster WITH (NOLOCK)
						WHERE GenderID = @GenderID
						)
					)
			BEGIN
				INSERT INTO [dbo].GenderMaster (GenderText)
				VALUES (@GenderText)

				SET @ID = IDENT_CURRENT('GenderMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].GenderMaster
				SET GenderText = @GenderText
				WHERE GenderID = @GenderID

				SET @ID = @GenderID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

