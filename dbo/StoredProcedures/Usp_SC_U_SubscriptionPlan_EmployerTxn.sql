
-- =========================================================
-- Author:		 Suchit Khunt
-- Create date:  06/01/2021
-- Description:	 Update Subscription Status
-- EXEC command: Usp_SC_U_SubscriptionPlan_EmployerTxn 12,2
-- ==========================================================
CREATE PROCEDURE[Usp_SC_U_SubscriptionPlan_EmployerTxn]
@SubscriptionEmployerTxnID AS INT = 0 ,
@SubscriptionPlanID AS INT = 0,
@ModifiedBy AS INT = 0 
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		BEGIN TRANSACTION;
			UPDATE SubscriptionEmployerTxn 
				SET  SubscriptionPlanID = @SubscriptionPlanID
					,ModifiedBy = @ModifiedBy
					,ModifiedDate = GETUTCDATE()
				WHERE SubscriptionEmployerTxnID = @SubscriptionEmployerTxnID
		COMMIT TRANSACTION;
	SELECT @SubscriptionEmployerTxnID;				 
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

