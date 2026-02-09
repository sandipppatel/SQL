

CREATE PROCEDURE [Beta_usp_IU_MailProtocolMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- =============================================
	@MailProtocolID	INT = 0
	,@ProtocolName VARCHAR(50) = NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ProtocolName <> ''
				AND @ProtocolName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM MailProtocolMaster WITH (NOLOCK)
						WHERE MailProtocolID = @MailProtocolID
						)
					)
				BEGIN
					INSERT INTO [dbo].MailProtocolMaster (ProtocolName)
					VALUES (@ProtocolName)

					SET @ID = IDENT_CURRENT('MailProtocolMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].MailProtocolMaster
						SET ProtocolName = @ProtocolName							
					WHERE MailProtocolID = @MailProtocolID

					SET @ID = @MailProtocolID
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

