


CREATE PROCEDURE [usp_Delete_ClientDoableAndDonts]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.ClientDoableAndDonts
-- Parameters	: Exec [usp_Delete_ClientDoableAndDonts] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 
	@ClientDoableAndDontsID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClientDoableAndDonts WITH(NOLOCK)
				WHERE ClientDoableAndDontsID = @ClientDoableAndDontsID
				)
		BEGIN
			DELETE
			FROM ClientDoableAndDonts
			WHERE  ClientDoableAndDontsID = @ClientDoableAndDontsID

			SET @ID = @ClientDoableAndDontsID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

