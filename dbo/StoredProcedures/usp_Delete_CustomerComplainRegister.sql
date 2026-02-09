
CREATE PROCEDURE [usp_Delete_CustomerComplainRegister]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 13-10-2016
-- Description	: Delete  CustomerComplainRegister (Do Softdelete here...)
-- Parameters	: Exec [usp_Delete_CustomerComplainRegister] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for  CustomerComplainRegister Table 
	@CustomerComplainRegisterID INT = 0
	,@UserID   INT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CustomerComplainRegister WITH(NOLOCK)
				WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID
				)
		BEGIN
			UPDATE CustomerComplainRegister SET IsActive = 0,ModifiedBy = @UserID,ModifiedDate = Getdate()
			WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID

			SET @ID = @CustomerComplainRegisterID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

