


CREATE PROCEDURE [Usp_GetAll_EmploymentHealthInsuranceByOATXN]
-- =============================================
-- Author		: Nehal T
-- Create date	: 03-30-2017
-- Description	: Get  Employment HealthInsurance
-- Parameters	: Exec [Usp_GetAll_EmploymentHealthInsuranceByOATXN] 2174
						/*Parameters will pass soon*/
-- =============================================
 
-- Parameters for EmploymentHealthInsurance Table
 @EmploymentOATXNID  INT =0
AS
BEGIN
	BEGIN TRY	
		SELECT  
			ER.EmploymentHealthInsuranceID
				,HIM.HealthInsuranceName
				,CAST (IsInsured AS INT) as IsInsuredHI--=CASE WHEN ER.IsInsured=1 THEN 1 ELSE 0 END
				,HICT.TypeOfCoverage				
				,StartDate=CONVERT(VARCHAR(15),ER.StartDate,101) 
				,EndDate=CONVERT(VARCHAR(15),ER.EndDate,101)
				,EHIM.MembershipID
				,EHICO.CostToCompany
				,EHICO.OutOfPocket
				,EHICO.CostToCompanyRateTypeID
				,EHICO.OutOfPocketRateTypeID
				,EHIC.Comments				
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

						
		WHERE ER.EmploymentOATXNID=@EmploymentOATXNID

		OPTION (RECOMPILE);		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

