


CREATE PROCEDURE [Beta_usp_Delete_CustomerComplainStatusMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 08/09/2017
-- Description	: Delete dbo.CustomerComplainStatusMaster
-- Parameters	: Exec [usp_Delete_CustomerComplainStatusMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for CustomerComplainStatusMaster Table 
	@CustomerComplainStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CustomerComplainStatusMaster WITH(NOLOCK)
				WHERE CustomerComplainStatusID = @CustomerComplainStatusID
				)
		BEGIN
			DELETE
			FROM CustomerComplainStatusMaster
			WHERE CustomerComplainStatusID = @CustomerComplainStatusID

			SET @ID = @CustomerComplainStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

