CREATE PROCEDURE [Beta_usp_Get_Employment_Rates]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 24/02/2019
-- Description	: GET  EmploymentRate
-- Parameters	: Exec [Beta_usp_Get_Employment_Rates] 
-- =============================================
 @EmploymentRateID INT = 0
 ,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY	
		
		SELECT  ER.EmploymentRateID
				,IsExempt
				,ER.ExemptBillRateFromClient
				,ER.ExemptPayRateToCandidate
				,ER.ExemptOverTimeRate
				,ExemptPayRateTypeID=ER.PayRateTypeID
				,PT.PayRateTypeText
				,EffectiveStartDate=CONVERT(VARCHAR(15),ER.EffectiveStartDate,101) 
				,EffectiveEndDate=CONVERT(VARCHAR(15),ER.EffectiveEndDate,101)
		FROM EmploymentRate ER WITH(NOLOCK) 
		INNER JOIN PayRateTypeMaster PT WITH(NOLOCK)
			ON PT.PayRateTypeID=ER.PayRateTypeID
		WHERE ER.EmploymentRateID=@EmploymentRateID AND ER.CompanyID=@CompanyID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

