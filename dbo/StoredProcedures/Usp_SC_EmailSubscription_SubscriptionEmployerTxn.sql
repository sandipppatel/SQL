
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 13-01-2022
-- Description:	Update Email Subscription
-- =============================================
CREATE PROCEDURE [Usp_SC_EmailSubscription_SubscriptionEmployerTxn]
@SubscriptionEmployerTxnID AS INT = 0,
@IsEmailSubscribe AS BIT 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			UPDATE SubscriptionEmployerTxn 
				SET IsEmailSubscribe = @IsEmailSubscribe WHERE SubscriptionEmployerTxnID = @SubscriptionEmployerTxnID
		COMMIT TRANSACTION;
	SELECT @SubscriptionEmployerTxnID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

