

CREATE PROCEDURE [Beta_usp_Get_ContractMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: ContractMaster for individual ContractID
	--Parameters	: Exec [Usp_Get_ContractMaster] @ContractID=1
	-- =============================================
	@CompanyID TINYINT=1
	,@ContractID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ContractID
			,ContractName
			,ContractNote
			,CompanyID
			,IsActive
			,ContractTypeID
		FROM ContractMaster WITH (NOLOCK)
		WHERE ContractID = @ContractID AND CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

