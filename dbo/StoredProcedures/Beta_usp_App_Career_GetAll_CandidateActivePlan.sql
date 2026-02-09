

CREATE PROCEDURE [Beta_usp_App_Career_GetAll_CandidateActivePlan]
--====================================================================
-- Author		: Surbhi Yadav
-- Create date	: 09-06-2021
-- Description	: Get All Record of dbo.InsurancePlan By Candidate
--Parameters	: Exec [Beta_usp_App_Career_GetAll_CandidateActivePlan] 
-- ====================================================================
	
@CandidateID INT = 0
,@SelectionID INT = 0
,@year INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		Declare @IsExistsCandidatePlan INT=0

		 
		SET @IsExistsCandidatePlan =(SELECT  DISTINCT 1 
		FROM CandidatePlanTxn CPT WITH(NOLOCK)
		INNER JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		WHERE CandidateID = @CandidateID AND SelectionID = @SelectionID
		AND IP.Year=@year
		AND CPT.year=@year)
		

		IF(ISNULL(@IsExistsCandidatePlan,0) =1 )
			BEGIN
				SELECT ROW_NUMBER() OVER(ORDER BY CPT.CandidatePlanTxnID ASC) AS RowNum
					,CPT.InsurancePlanID
					,ITM.InsuranceName
					,IP.HealthInsuranceID
					,IP.HealthInsuranceCoverageTypeID
					,HIM.HealthInsuranceName 
					,CPT.CreatedDate
					,CASE WHEN CPT.IsEnrollorDecline > 0 THEN 'Enroll' ELSE 'Decline' END AS PlanType
				FROM CandidatePlanTxn CPT WITH(NOLOCK)
				INNER JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
				INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
				INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
				WHERE CandidateID = @CandidateID AND SelectionID = @SelectionID
				AND IP.Year=@year
			END
		ELSE
			BEGIN
				SELECT Top 1 ROW_NUMBER() OVER(ORDER BY CPT.CandidatePlanTxnID ASC) AS RowNum
				,CPT.InsurancePlanID
				,'--' as InsuranceName
				,0 as HealthInsuranceID
				,0 as HealthInsuranceCoverageTypeID
				,'--' as HealthInsuranceName 
				,CPT.CreatedDate
				,CASE WHEN CPT.IsEnrollorDecline > 0 THEN 'Enroll' ELSE 'Decline' END AS PlanType
				FROM CandidatePlanTxn CPT WITH(NOLOCK)		
				WHERE CandidateID = @CandidateID AND SelectionID = @SelectionID AND  CPT.InsurancePlanID = 0	
				AND CPT.Year=@year
			END



		--SELECT IP.InsuranceTypeID
		--,ITM.InsuranceName
		--,HIM.HealthInsuranceID
		--,HIM.HealthInsuranceName
		--,IP.Year
		--,IP.Description
		--,PriceOne = (Select Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = YEAR(GETDATE()-1)-1 AND IPP.HealthInsuranceCoverageTypeID = 1)
		--,PriceTwo = (Select Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = YEAR(GETDATE()-1) -1AND IPP.HealthInsuranceCoverageTypeID = 2)
		--,PriceThree = (Select Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = YEAR(GETDATE()-1)-1 AND IPP.HealthInsuranceCoverageTypeID = 3)
		--,PriceFour = (Select Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = YEAR(GETDATE()-1)-1 AND IPP.HealthInsuranceCoverageTypeID = 4)
		--FROM InsurancePlan IP WITH(NOLOCK) 
		--INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		--INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		--WHERE IP.Year = YEAR(GETDATE()) -1
		
		--GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.Description

		--Order by IP.InsuranceTypeID ASC
				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

