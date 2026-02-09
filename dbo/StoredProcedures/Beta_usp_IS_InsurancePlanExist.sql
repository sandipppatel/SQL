


CREATE PROCEDURE [Beta_usp_IS_InsurancePlanExist]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16 Oct 2021
	-- Description	: Insurance Plan for individual InsurancePlanID
	--Parameters	: Exec [Usp_IS_ZIPCodeExist] @ZIPCodeID=1
	-- =============================================
	@InsuranceTypeID INT = 0
	,@HealthInsuranceID INT = 0
	,@Year INT = 0
	,@ConsultantType INT = 0
	,@EmploymentType INT=0
	,@CompanyID tinyint=1

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT InsurancePlanID
		FROM InsurancePlan WITH(NOLOCK)
		WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceID = @HealthInsuranceID AND Year=@Year
			AND ConsultantType=@ConsultantType
			AND EmploymentType=@EmploymentType 
			AND CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

