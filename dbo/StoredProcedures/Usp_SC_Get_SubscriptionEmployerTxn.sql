
CREATE PROCEDURE [Usp_SC_Get_SubscriptionEmployerTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/09/2021
-- Description	: Retrive the Subscription Plan for employer based on @SubscriptionPlanID
-- EXEC Usp_SC_Get_SubscriptionEmployerTxn 217
-- =============================================
@SubscriptionEmployerTxnID INT=0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
			
		SELECT 
			--SubscriptionEmployerTxn
			SETxn.SubscriptionEmployerTxnID
			,SETxn.IsEmailSubscribe
			,SETxn.SubscriptionPlanID
			,SETxn.EmployerID
			,SETxn.MaxEmailSubscription
			,SETxn.MaxEmailRegister
			,SETxn.UsedAutomaticIndicator
			,SETxn.UsedEmailRegister
			,SETxn.CreatedBy
			,SETxn.CreatedDate
			
			,CM.ClientName

			--SubscriptionEmployerTxnHistory
			,SEH.MaxUniqueJob
			,SEH.UsedUniquejob
			,SEH.PaymentModeID
			,SEH.PlanStatusID
			,SEH.SubscriptionStatusID
			,SEH.UserID
			,SEH.StartDate
			,SEH.EndDate
			,SEH.InvoiceNumber
			,SEH.CreatedDate AS InvoiceDate
			 
			--PaypalSubscriberDetail
			,PSD.Email
			,PSD.FirstName
			,PSD.LastName
			,PSD.PayerID

			--SubscriptionEmployerTxnReference
			,SER.PaymentReferenceID
			,SER.PaypalResponse
			,SER.PaidPrice

			--SubscriptionPaypalResponse
			,SRP.OrderID
			,SRP.SubscriptionID
			,SRP.FacilitatorAccessToken

			--SubscriptionPlan
			,SP.SubscriptionPlanID
			,SP.PlanStatusID
			,SP.DisplayPlanName
			,SP.PayPalPlanName
			,SP.SubscriptionProductId
			,SP.PaypalPlanID
			,SP.Description
			,SP.UsageType
			,SP.IsQuantitySupported
			,SP.SortIndex
			,SP.IsMostPopular
			,SP.IsActive
			,SP.CompanyID 
			,SP.PlanLevel
			,SP.IsAddons

			 --SubscriptionPlan - At the time of payment
			,SPActual.DisplayPlanName AS DisplayPlanNamePrevious
			,SPActual.PayPalPlanName AS PayPalPlanNamePrevious	

			--SubscriptionBillingCycle
			,SBC.IntervalUnit
			,SBC.IntervalCount
			,SBC.TenureType
			,SBC.Sequence
			,SBC.TotalCycles
			,SBC.DeactiveDate
			--SubscriptionPlanTxn
			,SPT.SubscriptionPlanID
			,SPT.MaxUniqueJob
			,SPT.IsUniqueJobCarryForward
			,SPT.MaxEmailSubscription
			,SPT.MaxEmailRegister

			,SPPTxn.PriceValue

			,ISNULL(SETH.SubscriptionEmployerTxnHistoryID, 0) SubscriptionEmployerTxnHistoryID

		FROM SubscriptionEmployerTxn SETxn WITH(NOLOCK)
		INNER JOIN SubscriptionPlanPriceTxn SPPTxn WITH(NOLOCK)
			ON SETxn.SubscriptionPlanID = SPPTxn.SubscriptionPlanID
		LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)
			ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID 
		
		LEFT JOIN SubscriptionEmployerTxnReference SER WITH(NOLOCK)
			ON SER.SubscriptionEmployerTxnHistoryID=SEH.SubscriptionEmployerTxnHistoryID
			LEFT JOIN PaypalSubscriberDetail PSD WITH(NOLOCK)
			ON PSD.PaypalSubscriberDetailID=SER.PaypalSubscriberDetailID

		LEFT JOIN SubscriptionPaypalResponse SRP WITH(NOLOCK)
			ON SRP.SubscriptionPaypalResponselD=SER.SubscriptionPaypalResponseID
		LEFT JOIN SubscriptionPlan SP WITH(NOLOCK)
			ON SP.SubscriptionPlanID=SETxn.SubscriptionPlanID
		LEFT JOIN SubscriptionBillingCycle SBC WITH(NOLOCK)
			ON SBC.SubscriptionPlanID=SP.SubscriptionPlanID
		LEFT JOIN SubscriptionPlanTxn SPT WITH(NOLOCK)
			ON SPT.SubscriptionPlanID=SP.SubscriptionPlanID
		LEFT JOIN SubscriptionPlan SPActual WITH(NOLOCK)
			ON SPActual.SubscriptionPlanID = SER.SubscriptionPlanID
		LEFT JOIN ClientMaster CM WITH(NOLOCK) 
			ON SETxn.EmployerID = CM.ClientID
		CROSS APPLY (SELECT TOP 1 SubscriptionEmployerTxnHistoryID FROM SubscriptionEmployerTxnHistory
						WHERE SubscriptionEmployerTxnID = SETxn.SubscriptionEmployerTxnID
						ORDER BY CreatedDate DESC) SETH
		WHERE SETxn.SubscriptionEmployerTxnID=@SubscriptionEmployerTxnID
								
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

