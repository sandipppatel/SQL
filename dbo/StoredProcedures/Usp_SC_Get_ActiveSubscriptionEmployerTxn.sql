
CREATE PROCEDURE [Usp_SC_Get_ActiveSubscriptionEmployerTxn]
-- =============================================
-- Author		: Suchit Khunt
-- Create date	: 30/12/2021
-- Description	: Retrive the Active Subscription Plan for employer 
-- EXEC Usp_SC_Get_ActiveSubscriptionEmployerTxn 1
-- History
-- Date			Author      Details
-- 10/05/2022   Suchit      CarryForwardUniqueJob - filed added and redudant field removed
-- 27/06/2022	Suchit		Get data from Company instead of User
-- =============================================
@EmployerID INT=0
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
			,SETxn.UsedAutomaticIndicator
			,SETxn.UsedEmailRegister

			--SubscriptionEmployerTxnHistory
			,SEH.MaxUniqueJob
			,SEH.UsedUniqueJob
			,SEH.CarryForwardUniqueJob
			,SEH.PaymentModeID
			,SEH.PlanStatusID
			,SEH.SubscriptionStatusID
			,SEH.UserID
			,SEH.StartDate
			,SEH.EndDate
			,SEH.InvoiceNumber
			,SEH.CreatedDate AS InvoiceDate
			
			--SubscriptionEmployerTxnReferenceManual
			,SETR.PaypalSubscriberDetailID
			,SETR.ActualPrice
			,SETR.PaidPrice
			,SETR.DiscountPercentage
			,SETR.PaymentNote
			,SETR.PaymentAttachmentFilePath
			,SETR.PaymentDate

			--PaypalSubscriberDetail
			,PSD.Email
			,PSD.FirstName
			,PSD.LastName
			,PSD.PayerID
			--SubscriptionEmployerTxnReference
			,SER.PaymentReferenceID
			,SER.PaypalResponse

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
			,SP.MaxAutomaticIndicator
			,SP.MaxEmailRegister

			--SubscriptionBillingCycle
			,SBC.IntervalUnit
			,SBC.IntervalCount
			,SBC.TenureType
			,SBC.Sequence
			,SBC.TotalCycles
			,SBC.DeactiveDate

			--SubscriptionPlanTxn
			,SPT.SubscriptionPlanID 
			,SPT.IsUniqueJobCarryForward
			,SPT.MaxEmailSubscription
			,SPT.MaxEmailRegister

			,SPPTxn.PriceValue

			,ISNULL(SETH.SubscriptionEmployerTxnHistoryID, 0) SubscriptionEmployerTxnHistoryID

			,(ISNULL(SP.MaxAutomaticIndicator, 0) - ISNULL(SETxn.UsedAutomaticIndicator, 0)) AS RemainingAutomaticIndicator
			,(ISNULL(SP.MaxEmailRegister, 0) - ISNULL(SETxn.UsedEmailRegister, 0)) AS RemainingEmailRegister

		FROM SubscriptionEmployerTxn SETxn WITH(NOLOCK)
		INNER JOIN SubscriptionPlanPriceTxn SPPTxn WITH(NOLOCK)
			ON SETxn.SubscriptionPlanID = SPPTxn.SubscriptionPlanID
		LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)
			ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
		LEFT JOIN SubscriptionEmployerTxnReferenceManual SETR WITH(NOLOCK)
			ON SETR.SubscriptionEmployerTxnHistoryID=SEH.SubscriptionEmployerTxnHistoryID
		LEFT JOIN PaypalSubscriberDetail PSD WITH(NOLOCK)
			ON PSD.PaypalSubscriberDetailID=SETR.PaypalSubscriberDetailID
		LEFT JOIN SubscriptionEmployerTxnReference SER WITH(NOLOCK)
			ON SER.SubscriptionEmployerTxnHistoryID=SEH.SubscriptionEmployerTxnHistoryID
		LEFT JOIN SubscriptionPaypalResponse SRP WITH(NOLOCK)
			ON SRP.SubscriptionPaypalResponselD=SER.SubscriptionPaypalResponseID
		LEFT JOIN SubscriptionPlan SP WITH(NOLOCK)
			ON SP.SubscriptionPlanID=SETxn.SubscriptionPlanID
		LEFT JOIN SubscriptionBillingCycle SBC WITH(NOLOCK)
			ON SBC.SubscriptionPlanID=SP.SubscriptionPlanID
		LEFT JOIN SubscriptionPlanTxn SPT WITH(NOLOCK)
			ON SPT.SubscriptionPlanID=SP.SubscriptionPlanID
			CROSS APPLY (SELECT TOP 1 SubscriptionEmployerTxnHistoryID FROM SubscriptionEmployerTxnHistory
						WHERE SubscriptionEmployerTxnID = SETxn.SubscriptionEmployerTxnID
						ORDER BY CreatedDate DESC) SETH
		WHERE 
			SETxn.EmployerID = @EmployerID
			AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
			ORDER BY SETxn.CreatedDate DESC			 			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

