


CREATE PROCEDURE [Beta_usp_Delete_MailProtocolMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- =============================================
	@MailProtocolID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM MailProtocolMaster WITH(NOLOCK)
				WHERE MailProtocolID = @MailProtocolID
				)
		BEGIN
			DELETE
			FROM MailProtocolMaster
			WHERE MailProtocolID = @MailProtocolID

			SET @ID = @MailProtocolID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

