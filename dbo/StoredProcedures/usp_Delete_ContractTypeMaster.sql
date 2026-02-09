CREATE PROCEDURE [usp_Delete_ContractTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.ContractTypeMaster
-- Parameters	: Exec [usp_Delete_ContractTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for ContractTypeMaster Table 
	@ContractTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ContractTypeMaster WITH(NOLOCK)
				WHERE ContractTypeID = @ContractTypeID
				)
		BEGIN
			DELETE
			FROM ContractTypeMaster
			WHERE ContractTypeID = @ContractTypeID

			SET @ID = @ContractTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

