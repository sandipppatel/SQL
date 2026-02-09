

CREATE PROCEDURE [Beta_usp_Get_HealthInsuranceCoverageTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Health Insurance Coverage Type for individual ID
	--Parameters	: Exec [usp_Get_HealthInsuranceCoverageTypeMaster] @@HealthInsuranceCoverageTypeID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@HealthInsuranceCoverageTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT HealthInsuranceCoverageTypeID
			,TypeOfCoverage
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate			
		FROM HealthInsuranceCoverageType WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 HealthInsuranceCoverageTypeID = @HealthInsuranceCoverageTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

