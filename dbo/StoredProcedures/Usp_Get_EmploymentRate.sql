CREATE PROCEDURE [Usp_Get_EmploymentRate]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 13-01-2016
-- Description	: GET  EmploymentRate
-- Parameters	: Exec [Usp_Get_EmploymentRate] 
						/*Parameters will pass soon*/
-- =============================================
 
-- Parameters for EmploymentRate Table
 @EmploymentRateID INT = 0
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
						 WHERE ER.EmploymentRateID=@EmploymentRateID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

