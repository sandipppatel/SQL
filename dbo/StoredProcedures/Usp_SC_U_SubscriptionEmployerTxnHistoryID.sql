
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-01-2022
-- Description:	Update subscription employer txn history
-- =============================================
CREATE PROCEDURE[Usp_SC_U_SubscriptionEmployerTxnHistoryID]
@CurrentSubscriptionEmployerTxnHistoryID AS INT = 0,
@PreviousSubscriptionEmployerTxnHistoryID AS INT = 0,
@UserID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;			 
			UPDATE SubscriptionEmployerTxnHistory SET PreviousSubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID
			,ModifiedBy = @UserID
			,ModifiedDate = GETUTCDATE()
			WHERE SubscriptionEmployerTxnHistoryID = @CurrentSubscriptionEmployerTxnHistoryID
		COMMIT TRANSACTION;
	SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

