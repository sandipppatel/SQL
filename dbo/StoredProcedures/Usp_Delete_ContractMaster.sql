CREATE PROCEDURE [Usp_Delete_ContractMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Delete ContractMaster for individual 
	--Parameters	: Exec [Usp_Delete_ContractMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ContractID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ContractMaster WITH (NOLOCK)
				WHERE ContractID = @ContractID
				)
		BEGIN
			DELETE
			FROM ContractMaster
			WHERE ContractID = @ContractID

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

