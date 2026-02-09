CREATE PROCEDURE [usp_Get_ContractTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: ContractTypeMaster for individual ContractTypeID
	--Parameters	: Exec [Usp_Get_ContractTypeMaster] @ContractTypeID=1
	-- =============================================
	@ContractTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ContractTypeID
			,ContractTypeText
		FROM ContractTypeMaster WITH (NOLOCK)
		WHERE ContractTypeID = @ContractTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

