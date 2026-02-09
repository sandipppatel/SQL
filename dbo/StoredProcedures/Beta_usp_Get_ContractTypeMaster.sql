
CREATE PROCEDURE [Beta_usp_Get_ContractTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: ContractTypeMaster for individual ContractTypeID
	--Parameters	: Exec [Usp_Get_ContractTypeMaster] @ContractTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ContractTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ContractTypeID
			,ContractTypeText
		FROM ContractTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ContractTypeID = @ContractTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

