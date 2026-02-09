


CREATE PROCEDURE [Beta_usp_Delete_ContractTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.ContractTypeMaster
	-- Parameters	: Exec [usp_Delete_ContractTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for ContractTypeMaster Table 
	@CompanyID tinyint=1
	,@ContractTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ContractTypeMaster WITH(NOLOCK)
				WHERE ContractTypeID = @ContractTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ContractTypeMaster
			WHERE ContractTypeID = @ContractTypeID AND CompanyID=@CompanyID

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

