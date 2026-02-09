


CREATE PROCEDURE [Beta_usp_Get_InsurancePlan]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-12-2020
	-- Description	: InsurancePlan for individual InsurancePlanID
	--Parameters	: Exec [Beta_usp_Get_InsurancePlan] 1,72
	-- =============================================
	@CompanyID tinyint=1
	,@HealthInsuranceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT InsurancePlanID				
				,InsuranceTypeID
				,HealthInsuranceID				
				,PayRateTypeID
				,Year
				,Description
				,CompanyID
				,PriceOne = (Select Price From InsurancePlan WITH(NOLOCK) 
					WHERE HealthInsuranceCoverageTypeID = 1
						AND Year=IP.Year 
						AND ConsultantType=IP.ConsultantType 
						AND EmploymentType=IP.EmploymentType
						AND HealthInsuranceID=IP.HealthInsuranceID )
				,PriceTwo = (Select Price From InsurancePlan WITH(NOLOCK) 
					WHERE HealthInsuranceCoverageTypeID = 2
						AND Year=IP.Year 
						AND ConsultantType=IP.ConsultantType 
						AND EmploymentType=IP.EmploymentType
						AND HealthInsuranceID=IP.HealthInsuranceID )
												
				,PriceThree =(Select Price From InsurancePlan WITH(NOLOCK) 
					WHERE HealthInsuranceCoverageTypeID = 3
						AND Year=IP.Year 
						AND  ConsultantType=IP.ConsultantType 
						AND EmploymentType=IP.EmploymentType
						AND HealthInsuranceID=IP.HealthInsuranceID )
				,PriceFour =(Select Price From InsurancePlan WITH(NOLOCK) 
					WHERE  HealthInsuranceCoverageTypeID = 4
						AND Year=IP.Year 
						AND ConsultantType=IP.ConsultantType 
						AND EmploymentType=IP.EmploymentType
						AND HealthInsuranceID=IP.HealthInsuranceID 
						)
				,ISNULL(ConsultantType,0) as ConsultantType
				,ISNULL(EmploymentType,0) as EmploymentType
		FROM InsurancePlan IP WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 InsurancePlanID = @HealthInsuranceID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

