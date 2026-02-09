
-- =========================================================
-- Author:		 Sunil Patel
-- Create date:  18th FEB 2022
-- Description:	 Update Subscription Status
-- EXEC command: Usp_SC_U_SubscriptionPlan_EmployerTxn 3462
--Modified BY : Sunil Patel
--Modified Date : 17th March 2022
-- ==========================================================
CREATE PROCEDURE[USP_SC_U_EmployerJobScanTxn]
--@UserID INT=0, 
@ClientID AS INT = 0
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;

		BEGIN TRANSACTION;

		UPDATE SubscriptionEmployerTxnHistory 
				SET UsedUniqueJob = UsedUniqueJob + 1		
				--,ModifiedBy = @UserID
				--,ModifiedDate = GETUTCDATE()
				WHERE SubscriptionEmployerTxnID = 
				(
					SELECT  TOP 1  SEH.SubscriptionEmployerTxnID FROM 
					SubscriptionEmployerTxn SETxn WITH(NOLOCK)	
					INNER JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)
						ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
					WHERE 
						SETxn.EmployerID = @ClientID
						AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
						AND SEH.SubscriptionStatusID IN (1,3)
						ORDER BY SETxn.CreatedDate DESC
				)
			
		--RETURN REMAINING JOB SCAN COUNT
		--SELECT 			
		--isnull(sum(SPT.MaxUniqueJob + SEH.CarryForwardUniqueJob - SEH.UsedUniquejob),0)
		--FROM SubscriptionPlanTxn SPT WITH(NOLOCK)
		--LEFT JOIN SubscriptionEmployerTxn SETxn WITH(NOLOCK)
		--	ON SPT.SubscriptionPlanID=SETxn.SubscriptionPlanID		
		--LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)                                      
		--	ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
		--WHERE 
		--	SETxn.EmployerID = @ClientID
		--	AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
		--	AND SEH.SubscriptionStatusID=1

		EXEC USP_SC_Get_EmployerJobScanCount @ClientID

		COMMIT TRANSACTION;					 
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
		       ROLLBACK TRANSACTION; 
		EXEC dbo.Usperrorhandling;
	 SELECT 0;
	END CATCH;
    SET NOCOUNT OFF;
END

GO

