CREATE PROCEDURE [usp_Delete_PayRateTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.PayRateTypeMaster
-- Parameters	: Exec [usp_Delete_PayRateTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for PayRateTypeMaster table
	@PayRateTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PayRateTypeMaster WITH(NOLOCK)
				WHERE PayRateTypeID = @PayRateTypeID
				)
		BEGIN
			DELETE
			FROM PayRateTypeMaster
			WHERE PayRateTypeID = @PayRateTypeID

			SET @ID = @PayRateTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

