CREATE PROCEDURE [Usp_GetAll_EmploymentRateByOATXN]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 13-01-2016
-- Description	: Get  EmploymentRate
-- Parameters	: Exec [Usp_GetAll_EmploymentRateByOATXN] 
						/*Parameters will pass soon*/
-- =============================================
 
-- Parameters for EmploymentRate Table
 @EmploymentOATXNID  INT =0
AS
BEGIN
	BEGIN TRY	
		SELECT  ER.EmploymentRateID
				,IsExempt=CASE WHEN ER.IsExempt=1 THEN 'Yes' ELSE 'No' END
				,ER.ExemptBillRateFromClient
				,ER.ExemptPayRateToCandidate
				,ER.ExemptOverTimeRate
				,ER.PayRateTypeID
				,PT.PayRateTypeText
				,EffectiveStartDate=CONVERT(VARCHAR(15),ER.EffectiveStartDate,101) 
				,EffectiveEndDate=CONVERT(VARCHAR(15),ER.EffectiveEndDate,101)
		FROM EmploymentRate ER WITH(NOLOCK) 
			INNER JOIN PayRateTypeMaster PT WITH(NOLOCK)
			ON PT.PayRateTypeID=ER.PayRateTypeID
		WHERE ER.EmploymentOATXNID=@EmploymentOATXNID
		OPTION (RECOMPILE);		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

