CREATE PROCEDURE [Beta_usp_GetAll_Employment_HealthInsurance]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Get the Employee Health Insurance
--Parameters	: Exec [Beta_usp_GetAll_Employment_HealthInsurance] @EmploymentOATXNID=2621,@CompanyID=1	
-- =============================================
	@EmploymentOATXNID INT = 0,
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT  ER.EmploymentHealthInsuranceID
				,ER.EmploymentOATXNID
				,HIM.HealthInsuranceName
				,IsInsured
				,HICT.TypeOfCoverage				
				,HealthInsuranceStartDate=CONVERT(VARCHAR(15),ER.StartDate,101) 
				,HealthInsuranceEndDate=CONVERT(VARCHAR(15),ER.EndDate,101)
				,EHIM.MembershipID
				,CostToCompany=LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(EHICO.CostToCompany,0)))))+'/'+ISNULL(CPTM.PayRateTypeText,'')
				,OutOfPocket=LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(EHICO.OutOfPocket,0))))) +'/'+ISNULL(OPTM.PayRateTypeText,'')
				,EHIC.Comments
				,ITM.InsuranceName
			FROM EmploymentHealthInsurance ER WITH(NOLOCK)
			INNER JOIN HealthInsuranceMaster HIM WITH (NOLOCK) 
				ON HIM.HealthInsuranceID = ER.HealthInsuranceID
			INNER JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK)
				ON HICT.HealthInsuranceCoverageTypeID = ER.HealthInsuranceCoverageTypeID
			LEFT JOIN EmploymentHealthInsuranceMembership EHIM WITH(NOLOCK)
				ON EHIM.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID
			LEFT JOIN EmploymentHealthInsuranceComment EHIC WITH(NOLOCK)
				ON EHIC.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID
			LEFT JOIN EmploymentHealthInsuranceCost EHICO WITH(NOLOCK)
				ON EHICO.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID						
			LEFT JOIN PayRateTypeMaster CPTM WITH(NOLOCK) ON CPTM.PayRateTypeID=EHICO.CostToCompanyRateTypeID
			LEFT JOIN PayRateTypeMaster OPTM WITH(NOLOCK) ON OPTM.PayRateTypeID=EHICO.OutOfPocketRateTypeID
			Left Join InsuranceTypeMaster ITM WITH(NOLOCK) ON ITM.InsuranceTypeID = ER.InsuranceTypeID
			WHERE ER.EmploymentOATXNID=@EmploymentOATXNID
				AND ER.CompanyID=@CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

