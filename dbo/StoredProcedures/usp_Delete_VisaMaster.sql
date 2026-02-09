CREATE PROCEDURE [usp_Delete_VisaMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 22-01-2016
-- Description	: Delete dbo.VisaMaster
-- Parameters	: Exec [usp_Delete_VisaMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for VisaMaster table
	@VisaID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM VisaMaster WITH(NOLOCK)
				WHERE VisaID = @VisaID
				)
		BEGIN
			DELETE
			FROM VisaMaster
			WHERE VisaID = @VisaID

			SET @ID = @VisaID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

