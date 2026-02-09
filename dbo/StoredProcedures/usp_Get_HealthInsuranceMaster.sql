

CREATE PROCEDURE [usp_Get_HealthInsuranceMaster]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 03-28-2016
	-- Description	: HealthInsuranceMaster for individual HealthInsuranceID
	--Parameters	: Exec [Usp_Get_HealthInsuranceMaster] @HealthInsuranceID=1
	-- =============================================
	@HealthInsuranceID INT = 0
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
		FROM HealthInsuranceMaster WITH (NOLOCK)
		WHERE HealthInsuranceID = @HealthInsuranceID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

