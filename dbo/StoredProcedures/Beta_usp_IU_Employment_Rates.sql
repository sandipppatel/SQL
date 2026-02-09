CREATE PROCEDURE [Beta_usp_IU_Employment_Rates]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 24/02/2019
-- Description	: GET  EmploymentRate
-- Parameters	: Exec [Beta_usp_IU_Employment_Rates]
-- ============================================= 
 @EmploymentOATXNID	INT =0 
,@EmploymentRateID INT = 0 
,@IsExempt BIT =0
,@ExemptBillRateFromClient NUMERIC(9,2) =0
,@ExemptPayRateToCandidate NUMERIC(9,2)=0
,@ExemptOverTimeRate NUMERIC(9,2)=0
,@PayRateTypeID INT = 0
,@EffectiveStartDate DATETIME = NULL
,@EffectiveEndDate DATETIME = NULL
,@CompanyID TINYINT=0
	
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
 
			/* ----- Insert into dbo.EmploymentRate  Table    ---- */
			IF(NOT EXISTS (SELECT 1 FROM dbo.EmploymentRate WITH(NOLOCK)
				 WHERE EmploymentRateID = @EmploymentRateID AND CompanyID=@CompanyID)) 
				BEGIN   
					INSERT INTO [dbo].[EmploymentRate]
						([EmploymentOATXNID]
						,[IsExempt]
						,[ExemptBillRateFromClient]
						,[ExemptPayRateToCandidate]
						,[ExemptOverTimeRate]
						,[PayRateTypeID]
						,[EffectiveStartDate]
						,[EffectiveEndDate]
						,[CompanyID])
					VALUES
						(@EmploymentOATXNID 
						,@IsExempt 
						,@ExemptBillRateFromClient 
						,@ExemptPayRateToCandidate 
						,@ExemptOverTimeRate 
						,@PayRateTypeID 
						,@EffectiveStartDate 
						,@EffectiveEndDate
						,@CompanyID)
				END
			ELSE
				BEGIN
					UPDATE [dbo].[EmploymentRate]
					SET [IsExempt] = @IsExempt 
						,[ExemptBillRateFromClient] = @ExemptBillRateFromClient 
						,[ExemptPayRateToCandidate] = @ExemptPayRateToCandidate 
						,[ExemptOverTimeRate] = @ExemptOverTimeRate 
						,[PayRateTypeID] = @PayRateTypeID 
						,[EffectiveStartDate] = @EffectiveStartDate 
						,[EffectiveEndDate] = @EffectiveEndDate 
						,[EmploymentOATXNID] = @EmploymentOATXNID 
					WHERE EmploymentRateID=@EmploymentRateID AND CompanyID=@CompanyID
				END				
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

