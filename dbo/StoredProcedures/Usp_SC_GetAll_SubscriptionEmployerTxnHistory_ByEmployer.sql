
CREATE PROCEDURE[Usp_SC_GetAll_SubscriptionEmployerTxnHistory_ByEmployer]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-12-2021
-- Description	: Get subscription plan history for employer
-- EXEC Usp_SC_GetAll_SubscriptionEmployerTxnHistory_ByEmployer 3, 1, 50000
------------------------------------------------------------------------
/*  History
	User		Date			Description
	Suchit		27-06-2022		Add the missing fields compare to Usp_SC_GetAll_SubscriptionEmployerTxnHistory
*/
-- =============================================
 @EmployerID AS INT = 0
,@PageNo INT=0
,@PageSize INT=0

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		
		DECLARE @firstRecord INT
		
		IF (@PageSize = 0)
			BEGIN
				SET @PageSize = 20				
			END		

		SET @firstRecord = (@pageNo - 1) * @pageSize
		
		SELECT
			--SubscriptionEmployerTxnHistory 
			SETH.SubscriptionEmployerTxnID
			,SETxn.IsEmailSubscribe
			,SETH.MaxUniqueJob
			,SETH.UsedUniquejob
			,SETH.PaymentModeID
			,SETH.PlanStatusID
			,SETH.SubscriptionStatusID
			,SETH.UserID
			,SETH.StartDate
			,SETH.EndDate
			,SETH.CreatedBy
			,SETH.CreatedDate 
			,SETH.ModifiedBy
			,SETH.ModifiedDate
			
			,SETH.CreatedDate AS PaymentDate
			--SubscriptionEmployerTxnReferenceManual
			,SETR.PaypalSubscriberDetailID			
			,SETR.PaidPrice
			,SETR.PaypalResponse
		 
			,PSM.PlanStatusName
			
			--SubscriptionPlan
			,SP.DisplayPlanName
			,SP.PayPalPlanName
			,SP.SubscriptionProductId
			,SP.PaypalPlanID
			,SP.Description
			,SP.UsageType
			,SP.IsQuantitySupported
			,SP.PlanLevel
			,SP.IsAddons
			 
			 --SubscriptionPlan - At the time of payment
			,SPActual.DisplayPlanName AS DisplayPlanNamePrevious
			,SPActual.PayPalPlanName AS PayPalPlanNamePrevious	
								
			--SubscriptionPlanTxn
			,SPT.MaxUniqueJob
			,SPT.IsUniqueJobCarryForward
			,SPT.MaxEmailSubscription
			,SPT.MaxEmailRegister

			,SBC.IntervalUnit

			,PMM.PaymentModeName

			,UMC.DisplayUsername AS CreatedByName
			,(SELECT DisplayUsername FROM UserMaster WHERE UserID = SETH.ModifiedBy) AS ModifiedByName

			,COUNT(0) OVER() AS TotalCount
			 
		FROM SubscriptionEmployerTxnHistory SETH WITH(NOLOCK)
		INNER JOIN SubscriptionEmployerTxnReference SETR WITH(NOLOCK)
			ON SETR.SubscriptionEmployerTxnHistoryID =SETH.SubscriptionEmployerTxnHistoryID
		INNER JOIN SubscriptionEmployerTxn SETxn WITH(NOLOCK)
			ON SETxn.SubscriptionEmployerTxnID=SETH.SubscriptionEmployerTxnID
		INNER JOIN PlanStatusMaster PSM WITH(NOLOCK)
			ON PSM.PlanStatusID = SETH.PlanStatusID
		INNER JOIN SubscriptionPlan SP WITH(NOLOCK)
			ON SP.SubscriptionPlanID=SETxn.SubscriptionPlanID
		INNER JOIN SubscriptionPlanTxn SPT WITH(NOLOCK)
			ON SPT.SubscriptionPlanID=SP.SubscriptionPlanID
		INNER JOIN SubscriptionBillingCycle SBC WITH(NOLOCK)
			ON sbc.SubscriptionPlanID = sp.SubscriptionPlanID
		INNER JOIN PaymentModeMaster PMM WITH(NOLOCK)
			ON SETH.PaymentModeID = PMM.PaymentModeID	
		INNER JOIN UserMaster UMC WITH(NOLOCK)
			ON UMC.UserID = SETH.CreatedBy
		LEFT JOIN SubscriptionPlan SPActual WITH(NOLOCK)
			ON SPActual.SubscriptionPlanID = SETR.SubscriptionPlanID
					
		WHERE 
			SETxn.EmployerID=@EmployerID
		ORDER BY SETH.SubscriptionEmployerTxnHistoryID DESC
		Offset @firstRecord ROWS
		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

