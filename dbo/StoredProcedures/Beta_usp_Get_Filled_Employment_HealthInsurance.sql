CREATE PROCEDURE [Beta_usp_Get_Filled_Employment_HealthInsurance]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 19/AUG/2019
-- Description	: Get the Filled Employee Health Insurance
--Parameters	: Exec [Beta_usp_Get_Filled_Employment_HealthInsurance] @EmploymentOATXNID=2621,@CompanyID=1	
-- =============================================
	@EmploymentOATXNID INT = 0,	
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SELECT TOP 1 eTXN.EmploymentOATXNID
				,HIM.HealthInsuranceID
				,IsInsured
				,HICT.TypeOfCoverage
				--,HealthInsuranceStartDate=CONVERT(VARCHAR(15),ER.StartDate,101) 
				--,HealthInsuranceEndDate=CONVERT(VARCHAR(15),ER.EndDate,101)
				,HealthInsuranceStartDate = CASE WHEN DATEDIFF(dd,OAM.OfferAcceptedStartDate,OAM.OfferAcceptedEndDate) > 60 THEN DATEADD(dd,60,ISNULL(ISNULL(ER.StartDate,OAM.OfferAcceptedStartDate),GETDATE())) ELSE OAM.OfferAcceptedStartDate END
				,HealthInsuranceEndDate = EOMONTH(ISNULL(ISNULL(ER.EndDate,OAM.OfferAcceptedEndDate),GETDATE()))  
				FROM OfferAcceptedTXN OAT WITH(NOLOCK)
					LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK) ON eTXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					LEFT JOIN EmploymentHealthInsurance ER WITH(NOLOCK) ON  eTXN.EmploymentOATXNID=ER.EmploymentOATXNID
					LEFT JOIN HealthInsuranceMaster HIM WITH (NOLOCK) ON HIM.HealthInsuranceID = ER.HealthInsuranceID
					LEFT JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK) ON HICT.HealthInsuranceCoverageTypeID = ER.HealthInsuranceCoverageTypeID						
					LEFT OUTER JOIN Employment E WITH(NOLOCK) ON ER.EmploymentOATXNID=E.EmploymentOATXNID										
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID
				AND eTXN.CompanyID=@CompanyID
			ORDER BY ER.CreatedDate DESC

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

