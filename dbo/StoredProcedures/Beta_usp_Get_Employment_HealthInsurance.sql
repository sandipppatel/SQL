CREATE PROCEDURE [Beta_usp_Get_Employment_HealthInsurance]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Employment Health Insurance for individual Employee
--Parameters	: Exec [Beta_usp_Get_Employment_HealthInsurance] @EmploymentHealthInsuranceID=1
-- =============================================
@EmploymentHealthInsuranceID INT = 0
,@companyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
 
    SELECT EHI.[EmploymentHealthInsuranceID]
		,EHI.[EmploymentOATXNID]
		,EHI.InsuranceTypeID
		,EHI.[HealthInsuranceID]
		,EHI.[IsInsured]
		,EHI.[HealthInsuranceCoverageTypeID]
		,HealthInsuranceStartDate=EHI.[StartDate]
		,HealthInsuranceEndDate=EHI.[EndDate]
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
	FROM [dbo].[EmploymentHealthInsurance] EHI WITH (NOLOCK)
	LEFT JOIN EmploymentHealthInsuranceComment COM WITH(NOLOCK) 
		ON com.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
	LEFT JOIN EmploymentHealthInsuranceMembership MEM WITH(NOLOCK) 
		ON MEM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
	LEFT JOIN EmploymentHealthInsuranceCost COST WITH(NOLOCK) 
		ON cost.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
	WHERE EHI.EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID
 	AND EHI.CompanyID=@companyID
	OPTION (RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

