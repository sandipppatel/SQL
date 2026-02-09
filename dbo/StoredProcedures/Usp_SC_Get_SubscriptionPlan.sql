
CREATE PROCEDURE [Usp_SC_Get_SubscriptionPlan]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/09/2021
-- Description	: Retrive the Subscription Plan based on @SubscriptionPlanID

-- =============================================
@SubscriptionPlanID INT=0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
			
		SELECT SP.SubscriptionPlanID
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
			,SP.CreatedBy
			,SP.CreatedDate
			,SP.ModifiedBy
			,SP.ModifiedDate
			,SP.CompanyID 
			,SP.PlanLevel
			,SP.IsAddons

			,SBC.IntervalUnit
			,SBC.IntervalCount
			,SBC.TenureType
			,SBC.Sequence
			,SBC.TotalCycles
			,SBC.DeactiveDate
			
			,SPT.SubscriptionPlanID
			,SPT.MaxUniqueJob
			,SPT.IsUniqueJobCarryForward
			,SPT.MaxEmailSubscription
			,SPT.MaxEmailRegister

		FROM SubscriptionPlan SP WITH(NOLOCK)
		INNER JOIN SubscriptionBillingCycle SBC WITH(NOLOCK)
			ON SBC.SubscriptionPlanID=SP.SubscriptionPlanID
		INNER JOIN SubscriptionPlanTxn SPT WITH(NOLOCK)
			ON SPT.SubscriptionPlanID=SP.SubscriptionPlanID
		WHERE SP.SubscriptionPlanID=@SubscriptionPlanID
								
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

