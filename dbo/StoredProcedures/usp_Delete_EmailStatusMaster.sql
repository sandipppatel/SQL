CREATE PROCEDURE [usp_Delete_EmailStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 19-01-2016
-- Description	: Delete dbo.EmailStatusMaster
-- Parameters	: Exec [usp_Delete_EmailStatusMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmailStatusMaster Table 
	@EmailStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailStatusMaster WITH(NOLOCK)
				WHERE EmailStatusID = @EmailStatusID
				)
		BEGIN
			DELETE
			FROM EmailStatusMaster
			WHERE EmailStatusID = @EmailStatusID

			SET @ID = @EmailStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

