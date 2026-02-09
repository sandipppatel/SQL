CREATE PROCEDURE [usp_Delete_EmailFolderMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.EmailFolderMaster
-- Parameters	: Exec [usp_Delete_EmailFolderMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmailFolderMaster Table 
	@EmailFolderID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailFolderMaster WITH(NOLOCK)
				WHERE EmailFolderID = @EmailFolderID
				)
		BEGIN
			DELETE
			FROM EmailFolderMaster
			WHERE EmailFolderID = @EmailFolderID

			SET @ID = @EmailFolderID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

