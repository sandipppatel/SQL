
CREATE PROCEDURE[Usp_SC_Get_SubscriptionPlans_ByPayPal]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-12-2021
-- Description:	Get subscription plans by paypal plan id
-- EXEC Usp_SC_Get_SubscriptionPlans_ByPayPal 'P-38F507875L442400FMGXRPEA'
-- =============================================
@PaypalPlanID AS VARCHAR(100) = NULL 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT
			sp.SubscriptionPlanID
			,sp.PlanStatusID
			,sp.SortIndex
			,sp.IsMostPopular
			,psm.PlanStatusName
			,sp.DisplayPlanName
			,sp.PayPalPlanName
			,sp.SubscriptionProductId
			,sp.PaypalPlanID
			,sp.Description
			,sp.UsageType
			,sp.PlanLevel
			,sp.IsAddons
			,sp.IsQuantitySupported
			,sbc.SubscriptionBillingCycleID
			,sbc.IntervalUnit
			,sbc.IntervalCount
			,sbc.TenureType
			,sbc.Sequence
			,sbc.TotalCycles
			,sppt.SubscriptionPlanPriceTxnID
			,sppt.CurrnacyCode
			,sppt.PriceValue
			,sppt.AffectedDateUtc
			,sppt.EndDateUtc
		FROM SubscriptionPlan sp WITH(NOLOCK)
		INNER JOIN SubscriptionBillingCycle sbc WITH(NOLOCK)
		ON sbc.SubscriptionPlanID = sp.SubscriptionPlanID
		INNER JOIN PlanStatusMaster psm WITH(NOLOCK)
		ON sp.PlanStatusID = psm.PlanStatusID
		CROSS APPLY
		 (
			SELECT TOP 1 SubscriptionPlanPriceTxnID, CurrnacyCode, PriceValue, AffectedDateUtc, EndDateUtc
			FROM SubscriptionPlanPriceTxn WITH(NOLOCK)
			WHERE SubscriptionPlanID = sp.SubscriptionPlanID  AND IsActive = 1 AND GETUTCDATE() >= AffectedDateUtc
			AND ((GETUTCDATE() <= EndDateUtc) OR (EndDateUtc IS NULL AND 1=1))
		 ) AS sppt 
		 WHERE 
			sp.PaypalPlanID =@PaypalPlanID
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

