

CREATE PROCEDURE [Beta_usp_Delete_ContractMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete ContractMaster for individual 
	--Parameters	: Exec [Usp_Delete_ContractMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ContractID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ContractMaster WITH (NOLOCK)
				WHERE ContractID = @ContractID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ContractMaster
			WHERE ContractID = @ContractID AND CompanyID=@CompanyID

			SET @ID = @ContractID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

