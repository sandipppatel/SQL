

CREATE PROCEDURE [Beta_usp_Get_InsuranceByTypeMaster]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 16-AUG-2019
	-- Description	: InsuranceByTypeMaster for individual InsuranceTypeID
	--Parameters	: Exec [Usp_Get_HealthInsuranceMaster] @InsuranceID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@InsuranceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT HealthInsuranceID
			,HealthInsuranceName						
		FROM HealthInsuranceMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 (InsuranceTypeID = @InsuranceID OR InsuranceTypeID = 0)
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

