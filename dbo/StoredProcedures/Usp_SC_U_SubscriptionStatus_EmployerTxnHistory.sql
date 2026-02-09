
-- =========================================================
-- Author:		 Suchit Khunt
-- Create date:  06/01/2021
-- Description:	 Update Subscription Status
-- EXEC command: Usp_SC_U_SubscriptionStatus_EmployerTxnHistory 12,2
-- ==========================================================
CREATE PROCEDURE[Usp_SC_U_SubscriptionStatus_EmployerTxnHistory]
@SubscriptionEmployerTxnHistoryID AS INT = 0 ,
@SubscriptionStatusID AS INT = 0,
@ModifiedBy AS INT = 0 
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		BEGIN TRANSACTION;
			UPDATE SubscriptionEmployerTxnHistory 
				SET SubscriptionStatusID = @SubscriptionStatusID
					,ModifiedBy = @ModifiedBy
					,ModifiedDate = GETUTCDATE()
				WHERE SubscriptionEmployerTxnHistoryID = @SubscriptionEmployerTxnHistoryID
		COMMIT TRANSACTION;
	SELECT @SubscriptionEmployerTxnHistoryID;				 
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

