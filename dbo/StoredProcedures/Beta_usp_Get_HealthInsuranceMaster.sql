

CREATE PROCEDURE [Beta_usp_Get_HealthInsuranceMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: HealthInsuranceMaster for individual HealthInsuranceID
	--Parameters	: Exec [Usp_Get_HealthInsuranceMaster] @HealthInsuranceID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@HealthInsuranceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT HealthInsuranceID
			,HealthInsuranceName
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,InsuranceTypeID			
		FROM HealthInsuranceMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 HealthInsuranceID = @HealthInsuranceID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

