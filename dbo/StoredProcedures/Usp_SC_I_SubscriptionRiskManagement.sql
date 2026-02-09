
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 02-02-2022
-- Description:	Insert Subscription Risk Management
-- =============================================
CREATE PROCEDURE[Usp_SC_I_SubscriptionRiskManagement]
@SubscriptionRiskManagementID AS INT = 0,
@SubscriptionEmployerTxnHistoryID AS INT = 0,
@LocalSubscriptionStatusID AS INT = 0,
@PayPalSubscriptionStatusID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		IF NOT EXISTS (SELECT TOP 1 * FROM SubscriptionRiskManagement SRM WITH(NOLOCK) WHERE SRM.SubscriptionEmployerTxnHistoryID = @SubscriptionEmployerTxnHistoryID
		AND SRM.LocalSubscriptionStatusID = @LocalSubscriptionStatusID 
		AND SRM.PayPalSubscriptionStatusID = @PayPalSubscriptionStatusID)
		BEGIN
			INSERT INTO [dbo].[SubscriptionRiskManagement]
			   ([SubscriptionEmployerTxnHistoryID]
			   ,[LocalSubscriptionStatusID]
			   ,[PayPalSubscriptionStatusID]
			   ,[CreatedDate])
			 VALUES
			   (@SubscriptionEmployerTxnHistoryID
			   ,@LocalSubscriptionStatusID
			   ,@PayPalSubscriptionStatusID
			   ,GETUTCDATE()) 
		END;			
		COMMIT TRANSACTION;
	SET @SubscriptionRiskManagementID = IDENT_CURRENT('SubscriptionRiskManagement');
	SELECT @SubscriptionRiskManagementID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

