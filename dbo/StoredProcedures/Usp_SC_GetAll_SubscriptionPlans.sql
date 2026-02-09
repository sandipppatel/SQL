
CREATE PROCEDURE[Usp_SC_GetAll_SubscriptionPlans]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 07-12-2021
-- Description:	Get all subscription plans
-- EXEC Usp_SC_GetAll_SubscriptionPlans 'SC-Indicator-16364704', 0
-- EXEC Usp_SC_GetAll_SubscriptionPlans null, 4
-- EXEC Usp_SC_GetAll_SubscriptionPlans 'SC-Indicator-16364704',0,1
-- =============================================
@SubscriptionProductId AS VARCHAR(150) = NULL,
@SubscriptionPlanID AS INT = 0,
@IsPlanOnly AS BIT = 0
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
			,sp.IsQuantitySupported
			,sp.PlanLevel
			,sp.IsAddons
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
			sp.IsActive = 1 
			AND sbc.IsActive = 1 
			AND sp.PlanStatusID = 3 -- ACTIVE 
			AND ((sp.SubscriptionPlanID = @SubscriptionPlanID) OR (@SubscriptionPlanID = 0 AND 1=1))
			AND ((sp.SubscriptionProductId = @SubscriptionProductId) OR (@SubscriptionProductId IS NULL AND 1=1))
			AND (SP.IsAddons != @IsPlanOnly OR (@IsPlanOnly = 0 AND 1 = 1))
		ORDER BY sp.SortIndex
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

