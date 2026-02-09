

CREATE PROCEDURE [Usp_Service_IU_EmailNotificationToUser]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 20-Jan-16
	-- Description	: Insert or update Usp_Service_IU_EmailNotificationToUser for individual 
	--Parameters	: Exec [Usp_Service_IU_EmailNotificationToUser] 
	-- =============================================
	@EmailNotificationToUserID INT
	,@IsMailSent BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		IF EXISTS (SELECT 1 FROM EmailNotificationToUser WITH (NOLOCK) WHERE EmailNotificationToUserID = @EmailNotificationToUserID)
			BEGIN
				--DELETE FROM EmailNotificationToUser WHERE EmailNotificationToUserID=@EmailNotificationToUserID
				UPDATE 	EmailNotificationToUser SET IsMailSent=@IsMailSent WHERE EmailNotificationToUserID=@EmailNotificationToUserID
			END				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

