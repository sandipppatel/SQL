

CREATE PROCEDURE [usp_Get_HealthInsuranceCoverageTypeMaster]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 03-29-2016
	-- Description	: Health Insurance Coverage Type for individual ID
	--Parameters	: Exec [usp_Get_HealthInsuranceCoverageTypeMaster] @@HealthInsuranceCoverageTypeID=1
	-- =============================================
	@HealthInsuranceCoverageTypeID INT = 0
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
		WHERE HealthInsuranceCoverageTypeID = @HealthInsuranceCoverageTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

