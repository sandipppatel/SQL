CREATE PROCEDURE [Usp_IU_ClientHiringEmail]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	: Insert or update ClientHiringEmail for individual 
	/*
	Parameters	: Exec [Usp_IU_ClientHiringEmail] 
*/
	-- =============================================
	@ClientID INT = 0
	,@HiringEmailText VARCHAR(MAX) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ClientID <> 0
				AND @ClientID IS NOT NULL
				)
		BEGIN
			IF (
					@HiringEmailText <> ''
					AND @HiringEmailText IS NOT NULL
					)
			BEGIN
				IF (
						NOT EXISTS (
							SELECT 1
							FROM ClientHiringEmail WITH (NOLOCK)
							WHERE ClientID = @ClientID
							)
						)
				BEGIN
					INSERT INTO [dbo].ClientHiringEmail (
						ClientID
						,HiringEmailText
						)
					VALUES (
						@ClientID
						,@HiringEmailText
						)
				END
				ELSE
				BEGIN
					UPDATE [dbo].ClientHiringEmail
					SET HiringEmailText = @HiringEmailText
					WHERE ClientID = @ClientID
				END
			END
			ELSE
				DELETE ClientHiringEmail
				WHERE ClientID = @ClientID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

