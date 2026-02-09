

CREATE PROCEDURE [Beta_Usp_App_Career_GetAll_InsurancePlan]
	-- =============================================
-- Author		: Surbhi Yadav
-- Create date	: 08-06-2021
-- Description	: Get All Record of dbo.InsurancePlan
--Parameters	: Exec [dbo].[Beta_Usp_App_Career_GetAll_InsurancePlan] 2021,2,0
-- =============================================
@YEAR			 INT = 0
,@ConsultantType INT = 0
,@EmploymentType INT = 0 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @URL VARCHAR(100) = NULL

		SELECT @URL = URLName FROM WebSiteUrl WHERE URLID = 9

		IF @ConsultantType is null 
		BEGIN
			SET @ConsultantType = 0 
		END
		IF @EmploymentType is null 
		BEGIN
			SET @EmploymentType = 0 
		END

		SELECT IP.InsuranceTypeID
		,ITM.InsuranceName
		,HIM.HealthInsuranceID
		,HIM.HealthInsuranceName		
		,IP.Year
		,IP.Description
		,PriceOne = (Select TOP 1 Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @YEAR AND IPP.HealthInsuranceCoverageTypeID = 1 AND IPP.ConsultantType = @ConsultantType AND IPP.EmploymentType = @EmploymentType )
		,PriceTwo = (Select TOP 1 Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @YEAR AND IPP.HealthInsuranceCoverageTypeID = 2 AND IPP.ConsultantType = @ConsultantType AND IPP.EmploymentType = @EmploymentType )
		,PriceThree = (Select TOP 1 Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @YEAR AND IPP.HealthInsuranceCoverageTypeID = 3 AND IPP.ConsultantType = @ConsultantType AND IPP.EmploymentType = @EmploymentType )
		,PriceFour = (Select TOP 1 Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @YEAR AND IPP.HealthInsuranceCoverageTypeID = 4 AND IPP.ConsultantType = @ConsultantType AND IPP.EmploymentType = @EmploymentType )
		,IP.ConsultantType
		,IP.EmploymentType
		,ISNULL(@URL+ CASE WHEN IP.ConsultantType=1 THEN 'Internal' ELSE 'External' END +'/'+ LTRIM(RTRIM(STR(IP.[YEAR])))
			+'/'+CASE WHEN IP.EmploymentType=1 THEN 'Contract' ELSE 'Permanent' END +'/'+ CR.FileName
			,'#!')as FileLink
		,ISNULL(CR.FileName,'') as FileName
		FROM InsurancePlan IP WITH(NOLOCK) 
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		LEFT JOIN InsurancePlanFileTxn IFT WITH (NOLOCK) ON IFT.HealthInsuranceID=IP.HealthInsuranceID AND IFT.[Year]=IP.[Year]
		LEFT JOIN ConsultantResource CR WITH(NOLOCK) ON  IFT.ConsultantResourceID=CR.ConsultantResourceID
		WHERE IP.Year = @YEAR 
			AND ((@ConsultantType > 0 and IP.ConsultantType = @ConsultantType) OR (@ConsultantType <= 0 and 1=1 ))
			AND ((@EmploymentType > 0 and IP.EmploymentType = @EmploymentType) OR (@EmploymentType <= 0 and 1=1 ))
		
		GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.Description,IP.ConsultantType
		,IP.EmploymentType, CR.FileName

		Order by IP.InsuranceTypeID ASC

							
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

