

CREATE PROCEDURE [Usp_IU_SubClient]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update SubClient for individual 
	/*Parameters	: Exec [Usp_IU_SubClient] 
*/
	-- =============================================
	@SubClientID INT = 0
	,@SubClientDescription VARCHAR(500) = NULL
	,@ClientID INT = 0
	,@SubClientCode VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SubClientDescription <> ''
				AND @SubClientDescription IS NOT NULL
				AND @ClientID <> 0
				AND @ClientID IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SubClient WITH (NOLOCK)
						WHERE SubClientID = @SubClientID
						)
					)
			BEGIN
				INSERT INTO [dbo].SubClient (
					SubClientDescription
					,ClientID
					,SubClientCode
					)
				VALUES (
					@SubClientDescription
					,@ClientID
					,@SubClientCode
					)

				SET @ID = IDENT_CURRENT('SubClient')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SubClient
				SET SubClientDescription = @SubClientDescription
					,ClientID = @ClientID
					,SubClientCode = @SubClientCode
				WHERE SubClientID = @SubClientID

				SET @ID = @SubClientID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

