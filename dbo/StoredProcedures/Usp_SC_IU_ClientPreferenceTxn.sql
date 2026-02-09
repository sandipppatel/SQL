


CREATE PROCEDURE [Usp_SC_IU_ClientPreferenceTxn]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/09/2024
-- Description	: Insert or update ClientPreferenceTxn for individual 
-- =============================================
	@ClientPreferenceTxnID INT=0
	,@KeyText VARCHAR(50)= 0
	,@ValueText NVARCHAR(MAX) = NULL
	,@ClientID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@ClientID>0)
			BEGIN
		IF (
				NOT EXISTS (
					SELECT 1
					FROM ClientPreferenceTxn WITH (NOLOCK)
					WHERE ClientID = @ClientID AND KeyText=@KeyText
					)
				)
		BEGIN
			INSERT INTO [dbo].ClientPreferenceTxn (ClientID,KeyText,ValueText)
			VALUES (@ClientID,@KeyText,@ValueText)

			SET @ID = IDENT_CURRENT('ClientPreferenceTxn')
		END
		ELSE
		BEGIN
			UPDATE [dbo].ClientPreferenceTxn
			SET ValueText=@ValueText 
			WHERE ClientID = @ClientID AND KeyText=@KeyText

			SET @ID = 1
		END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

