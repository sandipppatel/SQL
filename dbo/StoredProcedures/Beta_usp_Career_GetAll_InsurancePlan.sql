

CREATE PROCEDURE [Beta_usp_Career_GetAll_InsurancePlan]
	-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 14-01-2021
-- Description	: Get All Record of dbo.InsurancePlan
--Parameters	: Exec [Beta_usp_Career_GetAll_InsurancePlan] 2022,1,1
-- =============================================
	@Year Int=0, 
	@EmploymentType Int=0, 
	@ContractType Int=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
		SELECT IP.InsuranceTypeID
		,ITM.InsuranceName
		,HIM.HealthInsuranceID
		,HIM.HealthInsuranceName		
		,IP.Year
		,IP.Description
		,PriceOne = (Select Top 1 Price From InsurancePlan IPP WITH(NOLOCK) 
			WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 1 AND ConsultantType=@ContractType
				AND EmploymentType=@EmploymentType)
		,PriceTwo = (Select Top 1 Price From InsurancePlan IPP WITH(NOLOCK) 
			WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 2 AND ConsultantType=@ContractType
				AND EmploymentType=@EmploymentType)
		,PriceThree = (Select Top 1 Price From InsurancePlan IPP WITH(NOLOCK) 
			WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 3 AND ConsultantType=@ContractType
				AND EmploymentType=@EmploymentType)
		,PriceFour = (Select Top 1 Price From InsurancePlan IPP WITH(NOLOCK) 
			WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 4 AND ConsultantType=@ContractType
				AND EmploymentType=@EmploymentType )


		FROM InsurancePlan IP WITH(NOLOCK) 
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		WHERE IP.Year =@Year
		AND ConsultantType=@ContractType
		AND EmploymentType=@EmploymentType

		GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.Description

		Order by IP.InsuranceTypeID ASC
				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

