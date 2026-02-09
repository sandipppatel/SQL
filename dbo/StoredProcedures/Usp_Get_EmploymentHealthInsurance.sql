

CREATE PROCEDURE [Usp_Get_EmploymentHealthInsurance]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 03-28-2017
	-- Description	: Employment Health Insurance for individual Employee
	--Parameters	: Exec [Usp_Get_EmploymentHealthInsurance] @EmploymentHealthInsuranceID=1
	-- =============================================
	@EmploymentHealthInsuranceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
 
    SELECT EHI.[EmploymentHealthInsuranceID]
		,EHI.[EmploymentOATXNID]
		,EHI.[HealthInsuranceID]
		,EHI.[IsInsured] As IsInsuredHI
		,EHI.[HealthInsuranceCoverageTypeID]
		,EHI.[StartDate]
		,EHI.[EndDate]
		,COM.[Comments]
		,MEM.[MembershipID]
		,COST.[CostToCompany]
		,COST.[OutOfPocket]
		,COST.[CostToCompanyRateTypeID]
		,COST.[OutOfPocketRateTypeID]
		,EHI.[CreatedBy]
		,EHI.[CreatedDate]
		,EHI.[ModifiedBy]
		,EHI.[ModifiedDate]
	 FROM [dbo].[EmploymentHealthInsurance] as EHI WITH (NOLOCK)
				LEFT JOIN EmploymentHealthInsuranceComment as COM WITH(NOLOCK) ON com.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
				LEFT JOIN EmploymentHealthInsuranceMembership as MEM WITH(NOLOCK) ON MEM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
				LEFT JOIN EmploymentHealthInsuranceCost as COST WITH(NOLOCK) ON cost.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
		  WHERE EHI.EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID
 	OPTION (RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

